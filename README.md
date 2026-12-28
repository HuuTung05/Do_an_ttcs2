# PRESENT-80 và AES-128 trên FPGA

Đồ án Thực tập cơ sở 2 triển khai lõi mã hóa PRESENT-80 trên FPGA Artix-7 và so sánh tài nguyên với lõi AES-128 Secworks. Phần kiểm thử trên bo Arty A7-35T dùng Python để gửi bản rõ và khóa qua UART, sau đó nhận và đối chiếu bản mã.

## Cấu trúc thư mục

| Thư mục | Nội dung |
| `rtl/present_crypto/` | Lõi PRESENT-80, giao tiếp UART và testbench Vivado |
| `rtl/aes_crypto/` | Lõi AES-128 Secworks, wrapper và testbench Vivado |
| `model/` | Mô hình Python/C, vector `.mem` và script kiểm thử UART |

## Kiểm thử UART trên bo

1. Nạp thiết kế `top_arty` của project `present_crypto` lên bo Arty A7-35T.
2. Cài pySerial bằng `python -m pip install pyserial`.
3. Sửa cổng COM trong `model/uart_test_full.py` theo cổng Windows nhận diện.
4. Mở terminal trong thư mục `model/` và chạy `python uart_test_full.py`. Script gửi 8 byte bản rõ và 10 byte khóa, sau đó nhận 8 byte bản mã để đối chiếu.

## Kết quả

Ở cùng ràng buộc 100 MHz, lõi PRESENT-80 dùng 196 LUT và 217 FF. Lõi AES-128 dùng 1.717 LUT và 2.214 FF. Trên bo, hệ thống UART của PRESENT-80 đạt 4/4 vector chuẩn và 1.000/1.000 vector bổ sung.
