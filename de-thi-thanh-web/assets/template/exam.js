/* VÍ DỤ ĐẦY ĐỦ CÁC DẠNG CÂU HỎI - thay toàn bộ bằng nội dung đề thật */
const EXAM = {
  key: 'vi-du-lop-1',              /* mã riêng cho từng đề, để bài lưu không lẫn nhau */
  school: 'Tên trường',
  heading: 'The first term test – English 1',
  info: ['School year: 2026 – 2027 · Time allowed: 35 minutes', 'Làm bài trực tiếp trên điện thoại'],
  classHint: '1A',
  audio: 'audio.mp3',              /* null nếu đề không có phần nghe */
  showAnswersFrom: 3,              /* hiện đáp án từ lần nộp thứ 3; 0 = không bao giờ hiện */
  maxAttempts: 0,                  /* 0 = làm lại thoải mái; 1 = chỉ nộp một lần */
  sections: [
    {title: 'PART A: LISTENING · Nghe (3 pts)', tasks: [
      {type: 'drag', title: 'Task 1: Listen and number (1–4). (1 pt)', short: 'Nghe · Task 1', pt: .25, clip: [0, 82],
       hint: 'Nghe rồi kéo số 1, 2, 3, 4 thả vào hình đúng. Em cũng có thể chạm vào số rồi chạm vào hình.',
       items: [{pic: 'goat.png', ans: '3'}, {pic: 'hair.png', ans: '4'}, {pic: 'pencil.png', ans: '2'}, {pic: 'chips.png', ans: '1'}]},
      {type: 'choose', title: 'Task 2: Listen and tick (✓). (2 pts)', short: 'Nghe · Task 2', pt: .5, clip: [92, null],
       hint: 'Nghe và chọn hình đúng (A hoặc B).',
       items: [
         {options: [{pic: 'fish.png'}, {pic: 'chips.png'}], ans: 'A'},
         {options: [{pic: 'gate.png'}, {pic: 'girl.png'}], ans: 'A'},
         {options: [{pic: 'horse.png'}, {pic: 'head.png'}], ans: 'B'},
         {options: [{pic: 'bell.png'}, {pic: 'red.png'}], ans: 'B'}]}
    ]},
    {title: 'PART B: READING AND WRITING · Đọc và viết', tasks: [
      {type: 'choose', title: 'Task 1: Look and circle A or B.', short: 'Đọc viết · Task 1', pt: .5,
       hint: 'Nhìn hình và chọn từ đúng (A hoặc B).',
       example: {pic: 'can.png', options: ['chips', 'can'], ans: 'B'},
       items: [{pic: 'girl.png', options: ['girl', 'pencil'], ans: 'A'}, {pic: 'chips.png', options: ['fish', 'chips'], ans: 'B'}]},
      {type: 'write', title: 'Task 2: Look and write the word from the box.', short: 'Đọc viết · Task 2', pt: .5,
       hint: 'Nhìn hình và viết từ trong khung vào chỗ trống.',
       bank: ['dog', 'apple', 'cat', 'ball'], bankUsed: ['car'],
       example: {pic: 'car.png', text: 'I have a ___.', ans: 'car'},
       items: [{pic: 'apple.png', text: 'This is my ___.', ans: 'apple'}, {pic: 'cat.png', text: 'I have a ___.', ans: 'cat'}]},
      {type: 'write', title: 'Task 3: Write the missing letter.', short: 'Đọc viết · Task 3', pt: .5, maxlength: 1, width: 56,
       hint: 'Nhìn hình và viết chữ cái còn thiếu.',
       items: [{pic: 'bell.png', text: 'b___ll', ans: 'e'}]},
      {type: 'choose', labels: false, title: 'Task 4: Read and tick ✓ or ✗.', short: 'Đọc viết · Task 4', pt: .5,
       hint: 'Nhìn hình, đọc câu và chọn ✓ (đúng) hoặc ✗ (sai).',
       items: [{pic: 'dog.png', text: 'This is a dog.', options: ['✓', '✗'], ans: '✓'}]},
      {type: 'order', join: '', title: 'Task 5: Reorder the letters.', short: 'Đọc viết · Task 5', pt: .5,
       hint: 'Chạm vào các chữ cái để xếp thành từ đúng. Chạm vào chữ trong khung để bỏ ra.',
       items: [{pic: 'ball.png', tokens: ['l', 'a', 'b', 'l'], ans: 'ball'}]},
      {type: 'order', title: 'Task 6: Reorder the words.', short: 'Đọc viết · Task 6', pt: .5,
       hint: 'Chạm vào các từ để xếp thành câu đúng. Chạm vào từ trong khung để bỏ ra.',
       items: [{pic: 'car.png', tokens: ['have', 'car', '.', 'I', 'a'], ans: 'I have a car.'}]}
    ]}
  ]
};
