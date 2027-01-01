# List the speech segments of a listening file and what Windows speech recognition hears in each.
# Needs no ffmpeg or python. Usage:
#   powershell -NoProfile -ExecutionPolicy Bypass -File analyze-audio.ps1 -Audio <mp3> -Work <folder> [-Gap 1.2]
# -Gap: silence in seconds that splits two segments.
param([Parameter(Mandatory)][string]$Audio, [Parameter(Mandatory)][string]$Work, [double]$Gap = 1.2)
$ErrorActionPreference = 'Stop'
$Work = (New-Item -ItemType Directory -Force $Work).FullName
$src = Join-Path $Work ('in' + [IO.Path]::GetExtension($Audio))
Copy-Item -LiteralPath $Audio $src -Force

# 1. Decode to 16 kHz mono WAV with the codecs built into Windows
Add-Type -AssemblyName System.Runtime.WindowsRuntime, System.Speech
$null = [Windows.Storage.StorageFile, Windows.Storage, ContentType = WindowsRuntime]
$null = [Windows.Media.Transcoding.MediaTranscoder, Windows.Media, ContentType = WindowsRuntime]
$null = [Windows.Media.MediaProperties.MediaEncodingProfile, Windows.Media, ContentType = WindowsRuntime]
$ms = [System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object { $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 }
$op = @($ms | Where-Object { $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' })[0]
$ac = @($ms | Where-Object { $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncActionWithProgress`1' })[0]
function Wait-Op($o, $type) { $k = $op.MakeGenericMethod($type).Invoke($null, @($o)); $k.Wait(); $k.Result }
$in = Wait-Op ([Windows.Storage.StorageFile]::GetFileFromPathAsync($src)) ([Windows.Storage.StorageFile])
$dir = Wait-Op ([Windows.Storage.StorageFolder]::GetFolderFromPathAsync($Work)) ([Windows.Storage.StorageFolder])
$wav = Wait-Op ($dir.CreateFileAsync('a.wav', [Windows.Storage.CreationCollisionOption]::ReplaceExisting)) ([Windows.Storage.StorageFile])
$prof = [Windows.Media.MediaProperties.MediaEncodingProfile]::CreateWav([Windows.Media.MediaProperties.AudioEncodingQuality]::Low)
$prof.Audio = [Windows.Media.MediaProperties.AudioEncodingProperties]::CreatePcm(16000, 1, 16)
$prep = Wait-Op ((New-Object Windows.Media.Transcoding.MediaTranscoder).PrepareFileTranscodeAsync($in, $wav, $prof)) ([Windows.Media.Transcoding.PrepareTranscodeResult])
if (-not $prep.CanTranscode) { throw "Cannot decode: $($prep.FailureReason)" }
$ac.MakeGenericMethod([double]).Invoke($null, @($prep.TranscodeAsync())).Wait()

# 2. Split on silence
Add-Type -TypeDefinition @'
using System; using System.Collections.Generic;
public static class Segments {
  public static int Data(byte[] b) { int o = 12; while (System.Text.Encoding.ASCII.GetString(b, o, 4) != "data") o += 8 + BitConverter.ToInt32(b, o + 4); return o + 8; }
  public static List<double[]> Find(byte[] b, int o, double gap) {
    const int w = 800; var r = new List<double[]>(); double st = -1, last = -1; int n = (b.Length - o) / 2 / w;
    for (int i = 0; i < n; i++) {
      double e = 0; for (int j = 0; j < w; j++) { double v = BitConverter.ToInt16(b, o + (i * w + j) * 2); e += v * v; }
      if (Math.Sqrt(e / w) <= 250) continue;
      double t = i * 0.05;
      if (st < 0) st = t; else if (t - last > gap) { r.Add(new[] { st, last }); st = t; }
      last = t + 0.05;
    }
    if (st >= 0) r.Add(new[] { st, last });
    return r;
  }
}
'@
$b = [IO.File]::ReadAllBytes("$Work\a.wav"); $o = [Segments]::Data($b)
"Duration {0:n1}s" -f (($b.Length - $o) / 32000)
$segs = [Segments]::Find($b, $o, $Gap)

# 3. Rough transcript (single words are often misheard: compare with the script in the answer key)
$rec = [System.Speech.Recognition.SpeechRecognitionEngine]::InstalledRecognizers() | Where-Object { $_.Culture.Name -like 'en-*' } | Select-Object -First 1
if ($rec) {
  $fmt = New-Object System.Speech.AudioFormat.SpeechAudioFormatInfo 16000, ([System.Speech.AudioFormat.AudioBitsPerSample]::Sixteen), ([System.Speech.AudioFormat.AudioChannel]::Mono)
  $eng = New-Object System.Speech.Recognition.SpeechRecognitionEngine $rec
  $eng.LoadGrammar((New-Object System.Speech.Recognition.DictationGrammar))
} else { 'No English speech recognizer installed: times only.' }
foreach ($q in $segs) {
  $heard = @()
  if ($rec) {
    $st = [int]([math]::Max(0, $q[0] - 0.2) * 16000) * 2
    $len = [math]::Min([int](($q[1] - $q[0] + 0.5) * 16000) * 2, $b.Length - $o - $st)
    $buf = New-Object byte[] ($len + 32000); [Array]::Copy($b, $o + $st, $buf, 0, $len)
    $eng.SetInputToAudioStream((New-Object IO.MemoryStream(, $buf)), $fmt)
    for ($i = 0; $i -lt 6; $i++) { try { $r = $eng.Recognize() } catch { break }; if (-not $r) { break }; $heard += $r.Text }
  }
  "{0,7:n2} - {1,7:n2}  {2}" -f $q[0], $q[1], ($heard -join ' | ')
}
