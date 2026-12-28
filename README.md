# THỰC TẬP CƠ SỞ 2

## Đề tài 9: VGA pattern generator (color bar/lưới) test màn hình

### 1. Thông tin sinh viên

- Họ và tên: Hoàng Anh Tú
- Mã sinh viên: DT070154
- Lớp: DT7A
- Khoa: Điện tử - Vi mạch
- Giảng viên hướng dẫn: ThS. Nguyễn Thanh Ngọc

### 2. Giới thiệu đề tài

Thiết kế và triển khai bộ tạo mẫu tín hiệu VGA trên FPGA
Arty A7-35T nhằm kiểm tra khả năng hiển thị màu sắc
và đặc tính hình học của màn hình.

Hệ thống hỗ trợ hai chế độ hiển thị gồm tám dải màu
(Color Bar) và mẫu lưới (Grid).

### 3. Thông số kỹ thuật

| Thông số | Giá trị |
|---|---|
| Bo mạch | Arty A7-35T |
| Module | Pmod VGA |
| Cổng kết nối | JB, JC |
| Phần mềm | Vivado |
| Ngôn ngữ | Verilog, SystemVerilog |
| Clock đầu vào | 100 MHz |
| Clock pixel | 25,2 MHz |
| Độ phân giải | 640 × 480 |
| Tần số quét khung | 60 Hz |
| Định dạng màu | RGB444 |

### 4. Cấu trúc thư mục

| Thư mục | Nội dung |
|---|---|
| fpga | Mã nguồn Verilog, Testbench và file XDC |
| Vivado | File dự án Vivado |
| vivadoo | File .xpr dùng để chạy Vivado |
| Bitstream | File .bit dùng để nạp FPGA |
| demo.mp4 | Video thực nghiệm |


### 5. Chế độ hoạt động

| Điều khiển | Chức năng |
|---|---|
| SW0 = 0 | Hiển thị tám dải màu |
| SW0 = 1 | Hiển thị mẫu lưới |
| BTN0 | Reset hệ thống |

### 6. Kết quả kiểm chứng

- Mô phỏng thành công 3 khung hình liên tiếp.
- Tổng số chu kỳ kiểm tra: 1.260.000.
- Số điểm ảnh hữu ích mỗi khung: 307.200.
- Kiểm tra thành công chức năng reset và chuyển đổi mẫu.
- Hiển thị thành công hai mẫu trên màn hình thực tế.

### 7. Báo cáo và video thực nghiệm

- [Báo cáo PDF](bao_cao_ttcs_Hoang_Anh_Tu.pdf)
- [Báo cáo Word](bao_cao_ttcs_Hoang_Anh_Tu.docx)
- [Video thực nghiệm](demo.mp4)
