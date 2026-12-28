import serial
import time

# Cấu hình cổng COM 
COM_PORT = 'COM20' 
BAUD_RATE = 115200

def main():
    try:
        # 1. Mở kết nối UART
        # timeout=2: Nếu sau 2 giây không nhận đủ dữ liệu sẽ tự báo lỗi tránh treo máy
        ser = serial.Serial(port=COM_PORT, baudrate=BAUD_RATE, timeout=2)
        print(f"Đã mở cổng {COM_PORT} ở tốc độ {BAUD_RATE} baud.")

        # 2. Chuẩn bị dữ liệu (Test Vector cơ bản)
        # Sử dụng Test vector toàn số 0 giống hệt tb_system.sv
        plaintext = bytearray([0x00] * 8)   # 8 byte Plaintext
        key = bytearray([0x00] * 10)        # 10 byte Key
        
        # Nối 2 mảng lại thành 1 block 18 byte
        data_out = plaintext + key

        print(f"\n[TX] Đang gửi 18 bytes xuống FPGA...")
        print(f"     Plaintext : {plaintext.hex().upper()}")
        print(f"     Key       : {key.hex().upper()}")

        # 3. Đẩy dữ liệu xuống board
        ser.write(data_out)
        ser.flush() # Ép buffer đẩy toàn bộ dữ liệu đi ngay lập tức

        # 4. Chờ phần cứng xử lý và truyền về (có thể không cần, nhưng nên để cho ổn định)
        time.sleep(0.05)

        # 5. Đọc kết quả từ FPGA
        print(f"\n[RX] Đang chờ nhận 8 bytes Ciphertext...")
        data_in = ser.read(8) # Code sẽ dừng ở đây cho đến khi hứng đủ 8 byte hoặc hết 2 giây (timeout)

        # 6. Đánh giá kết quả
        if len(data_in) == 8:
            print(f"     Ciphertext: {data_in.hex().upper()}")
        else:
            print(f"     Lỗi: Chỉ nhận được {len(data_in)} bytes (Timeout). Dữ liệu rác: {data_in.hex().upper()}")

        # 7. Dọn dẹp
        ser.close()
        print("\nĐã đóng kết nối UART.")

    except serial.SerialException as e:
        print(f"\n[LỖI] Không thể mở cổng COM: {e}")
        print("-> Hãy kiểm tra lại: Cáp USB đã cắm chưa? Điền đúng tên cổng COM chưa? Có phần mềm nào (như Vivado Serial Terminal) đang chiếm cổng không?")

if __name__ == '__main__':
    main()