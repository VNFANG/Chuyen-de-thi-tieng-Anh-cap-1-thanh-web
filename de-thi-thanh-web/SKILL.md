---
name: de-thi-thanh-web
description: Chuyển đề kiểm tra hoặc phiếu bài tập Word (.docx) kèm file nghe (.mp3) thành trang web cho học sinh làm trên điện thoại, có hình, nút nghe từng phần, kéo thả, tự chấm điểm và lưu bài làm dở. Dùng skill này mỗi khi người dùng gửi đề thi, đề kiểm tra, phiếu ôn tập và muốn "chuyển thành web", "làm bài online", "tạo link cho học sinh hoặc phụ huynh", "làm giống đề trước", kể cả khi họ không nói chữ web. Cũng dùng khi sửa một bài đã tạo bằng skill này. Turns a Word exam plus listening audio into an interactive, self-marking web page.
---

# Đề thi Word thành trang web làm bài

Người dùng thường là giáo viên tiểu học, không rành kỹ thuật. Trả lời bằng tiếng Việt đơn giản. Học sinh làm bài trên điện thoại của phụ huynh, nên trang phải dễ bấm, chữ to và chạy được không cần đăng nhập.

## Có sẵn trong skill

- `assets/template/index.html`: trang hoàn chỉnh (giao diện, chấm điểm, audio, kéo thả, lưu bài). Thường chỉ cần thay `{{TITLE}}` và `{{SEARCH}}`.
- `assets/template/exam.js`: nội dung đề. Bản có sẵn là ví dụ đủ mọi dạng câu hỏi, đọc nó trước khi viết đề mới.
- `scripts/read-docx.ps1`: lấy chữ, hình và ảnh tổng hợp từ file Word.
- `scripts/analyze-audio.ps1`: tìm mốc thời gian và nghe thử file audio.
- `scripts/serve.ps1`: máy chủ nhỏ để chạy thử.

Script viết cho Windows PowerShell 5.1, không cần Python hay ffmpeg. Ở môi trường khác (Linux, cloud), đọc script rồi làm việc tương đương bằng công cụ có sẵn.

## Các bước

### 1. Đọc đề

```
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/read-docx.ps1 -Docx "<đề.docx>" -Out "<thư mục tạm mới>"
```

Xem `sheet.png` để biết từng hình là gì. Đề thường để hình ở nhiều chỗ, chữ không nói hình nào là con gì, nên phải nhìn mới ghép được.

Nếu đề không kèm đáp án, tự suy ra đáp án từ hình và báo rõ cho người dùng những câu cần họ xác nhận. Phần nghe mà không có lời nghe thì hỏi họ, vì nhận dạng giọng nói không đủ tin cậy để làm đáp án.

### 2. Đối chiếu đáp án với hình

File đáp án của đề hay bị lệch số câu hoặc chép sót từ đề cũ. So từng đáp án với hình. Chỗ nào lệch mà hình đã rõ thì sửa theo hình và báo lại; chỗ nào không chắc thì hỏi.

### 3. Tìm mốc thời gian file nghe

```
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/analyze-audio.ps1 -Audio "<nghe.mp3>" -Work "<thư mục tạm>"
```

Khoảng lặng dài nhất thường là chỗ chuyển Task. Đặt `clip: [đầu, cuối]` cho từng Task, chừa khoảng 1 giây ở hai đầu; Task cuối để `cuối` là `null`. Chữ nhận dạng được hay sai với từ đơn, chỉ dùng để kiểm tra thứ tự có khớp lời nghe trong đáp án.

### 4. Dựng trang

Tạo thư mục `web/` trong thư mục làm việc, chép `index.html` và `exam.js` vào, hình vào `web/img/` với tên dễ hiểu (`goat.png`), file nghe thành `web/audio.mp3`. Chỉ chép hình có dùng. Hình trên 300 KB thì thu nhỏ để điện thoại tải nhanh.

Viết lại `exam.js` theo đề. Chọn dạng:

| Trong đề | `type` |
|---|---|
| Listen and number, match với số | `drag` (kéo số vào hình) |
| Listen and tick, circle A/B/C, tô đáp án | `choose` |
| True/False, Yes/No, ✓/✗ | `choose` với `labels: false`, `ans` là chữ của lựa chọn |
| Điền từ, điền chữ cái thiếu (`___` là ô trống) | `write`; nhiều đáp án đúng thì `ans` là mảng |
| Xếp chữ cái thành từ | `order` với `join: ''` |
| Xếp từ thành câu | `order` |

Dạng nào chưa có thì thêm vào `index.html` theo đúng cách làm của các dạng kia, đừng ép đề sang dạng khác mà không nói.

Mặc định theo ý người dùng, trừ khi họ nói khác:
- Listen and number làm dạng **kéo thả**.
- **Bỏ phần Speaking**, kể cả trong bảng điểm. Tổng điểm là tổng các phần còn lại theo thang điểm của đề, và nói cho họ biết tổng là bao nhiêu.
- Câu ví dụ (số 0) hiện sẵn đáp án, không tính điểm.
- Bỏ ma trận đề và trang đáp án.
- Giữ nguyên tên trường, năm học, câu lệnh tiếng Anh như đề.
- `key` phải khác nhau giữa các đề, nếu không bài làm của đề này sẽ hiện ở đề kia.

Một file chỉ có một đề thì vào thẳng bài làm. Nhiều đề thì mỗi đề một artifact riêng, trừ khi họ muốn một trang danh sách.

### 5. Chạy thử trước khi giao

Chạy `scripts/serve.ps1 -Root "<web>"` rồi mở ở khung 375 px. Làm thử thật: kéo thả bằng chuột, bấm nghe từng Task và xem có dừng đúng chỗ, nộp bài với toàn bộ đáp án đúng (phải được điểm tối đa), nộp bài có câu sai, tải lại trang, bấm "Làm lại". Kiểm tra không có hình lỗi và trang không tràn ngang. Học sinh gặp lỗi chấm điểm thì giáo viên rất khó xử, nên bước này đáng làm kỹ. Xong thì tắt máy chủ.

### 6. Tạo link

Nếu có công cụ artifact: đọc hướng dẫn của nó, rồi xuất bản cả thư mục `web/` bằng công cụ gửi file (`index.html`, `exam.js`, `audio.mp3`, `img/...`). Khi sửa bài cũ, cập nhật đúng link cũ để phụ huynh không phải nhận link mới. Nếu không có công cụ artifact, gửi thư mục `web/` cho người dùng.

### 7. Bàn giao

Nói ngắn gọn: link, các phần trong bài, tổng điểm, những chỗ đã sửa hoặc cần họ xác nhận. Nhắc thêm:
- Link mới chỉ mình họ xem được. Họ tự bật công khai trong nút **Share** rồi thử bằng tab ẩn danh.
- Điểm không tự gửi về, phụ huynh chụp màn hình gửi cô.
- Học sinh được làm lại và thấy đáp án từ lần nộp thứ 3. Nếu lấy điểm chính thức thì đổi `maxAttempts` và `showAnswersFrom`. Cách này chỉ chặn trên cùng một trình duyệt, và người rành máy tính vẫn xem được đáp án trong mã trang.

Khi họ hỏi cách gửi, soạn sẵn tin nhắn Zalo cho phụ huynh: link, mở bằng Chrome hoặc Safari, bật loa, thời gian làm bài, gõ tên và lớp, chụp bảng điểm gửi cô.
