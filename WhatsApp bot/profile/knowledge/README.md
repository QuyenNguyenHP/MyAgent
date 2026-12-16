<!--
KIẾN THỨC – thả vào thư mục này các file .md, .txt, .csv, .pdf mà bot cần biết
(bảng giá, câu hỏi thường gặp, hướng dẫn, quy trình...). Có hiệu lực ngay ở tin nhắn tiếp theo.

Bot tự chọn cách dùng:
- Tổng dưới ~60.000 ký tự (và không có PDF): đưa hết vào prompt, bot "thuộc lòng" mọi thứ.
- Lớn hơn, hoặc có PDF: chế độ TRA CỨU. Prompt chỉ chứa mục lục (tên file + các tiêu đề);
  khi được hỏi, bot tự tìm (Grep) và đọc (Read) đúng đoạn cần rồi trả lời, kèm tên tài liệu nguồn.
- Thư mục core/: file đặt ở đây LUÔN được đưa vào prompt (cả trong chế độ tra cứu).
  Dành cho thông tin ngắn, hay hỏi: liên hệ, giờ làm việc, bảng giá chính.
Đổi cách dùng trong .env: KNOWLEDGE_MODE=auto | inline | search, KNOWLEDGE_INLINE_LIMIT=60000.

Để bot tra cứu đúng:
- Mỗi file một chủ đề, tên file rõ nghĩa (bao-hanh.md, ma-loi.md, bang-gia-2026.csv).
- Dùng tiêu đề ## cho từng mục: mục lục lấy từ các tiêu đề này.
- Bảng số liệu để dạng .csv, dòng đầu là tên cột, mỗi dòng đầy đủ thông tin.
- Ghi kèm tên gọi khác của cùng một thứ (gói A = gói cơ bản).
- Xoá bản cũ khi có bản mới, tránh hai file nói khác nhau.

Bot chỉ ĐỌC được thư mục này: không sửa, không xoá, không gửi file này cho người dùng
(chỉ trích dẫn nội dung). File muốn bot gửi được cho người dùng thì để trong store/.
File này chỉ có chú thích nên không được đưa vào bot.
-->
