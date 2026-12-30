# Đồng hồ kim analog VGA trên FPGA Arty A7-35T

**FPGA · VHDL · VGA**

Đồ án thiết kế hệ thống hiển thị đồng hồ kim analog thời gian thực bằng VHDL trên kit **Digilent Arty A7-35T** kết hợp **Pmod VGA**. Hình ảnh được dựng trực tiếp theo từng điểm ảnh (*per-pixel*) bằng thuật toán lượng giác ngay trên phần cứng (không dùng Frame Buffer), xuất tín hiệu VGA 640×480 @ 60 Hz; người dùng có thể chỉnh giờ, phút hoặc reset trực tiếp bằng nút nhấn trên kit.

Sinh viên: **Lưu Hoàng Duy** — MSSV: **DT070212**
Lớp: **DT7B** — Học viện Kỹ thuật Mật mã (KMA)
Giảng viên hướng dẫn: ThS. Nguyễn Thanh Ngọc

Video sản phẩm: https://drive.google.com/drive/u/0/folders/1bgkmExdtDYmKVMrExRDJ-OhblqlfqQvN

## Chức năng

- Đếm thời gian thực theo định dạng `hh:mm:ss` từ xung nhịp **100 MHz**; mặc định khởi tạo / reset về **12:00:00**.
- Lọc chống dội nút nhấn **20 ms** (2 tầng Flip-Flop chống siêu ổn định), tạo xung đơn 1 chu kỳ và hỗ trợ **auto-repeat** khi nhấn giữ (trễ **0,5 s**, tự lặp mỗi **0,12 s**).
- Dựng hình thủ tục (*per-pixel*) hoàn toàn bằng phần cứng, **không cần Frame Buffer (0 KB)**, tiết kiệm ~450 KB bộ nhớ so với cách lưu khung hình truyền thống.
- Áp dụng số học dấu phẩy tĩnh **Q10 (×1024)**, bảng tra `SIN_LUT` kết hợp nội suy tuyến tính bước **0,5°** và đối xứng 4 góc phần tư (rút gọn 60 vạch chia còn **16 hướng**).
- Kiến trúc **Pipeline 6 tầng** kết hợp **62 khối DSP48E1** (Vivado tự suy luận), đạt **Timing Closure ở 100 MHz** (`WNS = +0,266 ns`, `WHS = +0,076 ns`).
- Tạo tín hiệu VGA **640×480 @ 60 Hz** (khung tổng 800×525), đồng bộ ngang/dọc tích cực mức thấp (`hsync`, `vsync`), hỗ trợ **12-bit màu RGB444 (4096 màu)**.

## Phần cứng và điều khiển

Thiết kế triển khai trên kit **Digilent Arty A7-35T** (chip Artix-7 XC7A35T, clock 100 MHz) kết hợp module **Pmod VGA** (cắm cổng **JB, JC**, dùng mạng điện trở thang **R-2R** chuyển đổi DAC thụ động sang mức tương tự 0 V – 0,7 V cho 3 kênh màu RGB).

| Nút trên kit | Cổng RTL | Chức năng |
| --- | --- | --- |
| BTN0 | `btn_rst` | Reset đồng hồ về `12:00:00` |
| BTN1 | `btn_hour` | Chỉnh giờ (+1 giờ, mod 24; giữ nút để tua nhanh) |
| BTN2 | `btn_min` | Chỉnh phút (+1 phút, mod 60; giữ nút để tua nhanh) |

Các cổng video ở top-level là `VGA_HS_O`, `VGA_VS_O`, `VGA_R[3:0]`, `VGA_G[3:0]` và `VGA_B[3:0]`.

## Kiến trúc

`top.vhd` kết nối các khối chính:

| Module | Vai trò |
| --- | --- |
| `vga_sync` | Tạo định thời VGA 640×480 @ 60 Hz (khung 800×525), xuất `h_count`, `v_count`, `hsync`, `vsync`, `video_on` |
| `debounce` | Đồng bộ 2 FF, lọc dội phím 20 ms, phát xung đơn và tạo auto-repeat khi nhấn giữ |
| `time_counter` | Chia xung 100 MHz thành nhịp 1 s, quản lý thanh ghi giờ/phút/giây và xử lý chỉnh tay/reset |
| `trig_pkg` | Gói lượng giác cung cấp bảng tra `sin`/`cos` định dạng dấu phẩy tĩnh Q10 |
| `font_pkg` | Gói ROM font bitmap lưu dữ liệu vẽ các chữ số chỉ giờ từ **1 đến 12** |
| `clock_renderer` | Dựng hình thời gian thực bằng Pipeline 6 tầng: tính góc, nội suy sin/cos, vẽ mặt, viền, vạch chia, số, 3 kim và trộn màu |

## Cấu trúc repository

| Thư mục/tệp | Nội dung |
| --- | --- |
| `rtl/` | Các module thiết kế VHDL (`top.vhd`, `debounce.vhd`, `time_counter.vhd`, `vga_sync.vhd`, `clock_renderer.vhd`, `trig_pkg.vhd`, `font_pkg.vhd`) |
| `testbench/` | Tệp mô phỏng kiểm thử toàn hệ thống (`tb_top.vhd`, `tb_vga_sync.vhd`) |
| `constraints/` | Tệp gán chân XDC cho kit Arty A7-35T và Pmod VGA |
| `Bao_cao/` | Báo cáo đồ án dạng PDF |

## Báo cáo

- [Báo cáo đồ án Đồng hồ kim VGA — trang file trên GitHub](https://github.com/LUUHOANGDUY/Analog-Clock/blob/master/TTCS2.pdf)
- [Tải trực tiếp báo cáo PDF](https://github.com/LUUHOANGDUY/Analog-Clock/raw/refs/heads/master/TTCS2.pdf)
