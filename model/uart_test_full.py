import serial
import time
import os

# ================= CẤU HÌNH UART =================
COM_PORT = 'COM19' 
BAUD_RATE = 115200
# =================================================

# 4 Vector chuẩn của thuật toán PRESENT-80
STANDARD_VECTORS = [
    {"pt": "0000000000000000", "key": "00000000000000000000", "expected_ct": "5579C1387B228445"},
    {"pt": "0000000000000000", "key": "FFFFFFFFFFFFFFFFFFFF", "expected_ct": "E72C46C0F5945049"},
    {"pt": "FFFFFFFFFFFFFFFF", "key": "00000000000000000000", "expected_ct": "A112FFC72F68417B"},
    {"pt": "FFFFFFFFFFFFFFFF", "key": "FFFFFFFFFFFFFFFFFFFF", "expected_ct": "3333DCD3213210D2"}
]

def send_and_verify(ser, pt_hex, key_hex, expected_ct_hex, test_name="Test"):
    """Hàm gửi dữ liệu xuống FPGA và kiểm tra kết quả"""
    try:
        # Xóa sạch dữ liệu rác còn kẹt trong buffer từ lần test trước
        ser.reset_input_buffer()
        ser.reset_output_buffer()

        # Chuyển chuỗi Hex thành mảng byte
        pt_bytes = bytes.fromhex(pt_hex)
        key_bytes = bytes.fromhex(key_hex)
        
        # Nối mảng
        data_out = pt_bytes + key_bytes

        # Đẩy dữ liệu xuống board
        ser.write(data_out)
        ser.flush()
        
        # Tăng thời gian chờ lên một chút để FPGA kịp xả hết dữ liệu
        time.sleep(0.1) 

        # Đọc 8 bytes Ciphertext trả về
        data_in = ser.read(8)
        # Đánh giá
        if len(data_in) == 8:
            ct_received = data_in.hex().upper()
            if ct_received == expected_ct_hex.upper():
                print(f"[PASS] {test_name}: CT = {ct_received}")
                return True
            else:
                print(f"[FAIL] {test_name}")
                print(f"       Kỳ vọng : {expected_ct_hex.upper()}")
                print(f"       Thực tế : {ct_received}")
                return False
        else:
            print(f"[FAIL] {test_name} - Lỗi Timeout, chỉ nhận được {len(data_in)} bytes.")
            return False

    except Exception as e:
        print(f"[LỖI] Trong quá trình truyền nhận: {e}")
        return False

def test_separate_files(ser, pt_file="pt.mem", key_file="key.mem", ct_file="ct.mem"):
    """Hàm đọc song song 3 file .mem và test 1000 vectors"""
    # Kiểm tra xem cả 3 file có tồn tại không
    if not (os.path.exists(pt_file) and os.path.exists(key_file) and os.path.exists(ct_file)):
        print(f"\n[!] Bỏ qua test ngẫu nhiên: Không tìm thấy đủ 3 file '{pt_file}', '{key_file}', '{ct_file}'.")
        return

    print(f"\n--- BẮT ĐẦU TEST 1000 VECTORS TỪ: {pt_file}, {key_file}, {ct_file} ---")
    pass_count = 0
    total_count = 0

    # Mở đồng thời cả 3 file
    with open(pt_file, 'r') as f_pt, open(key_file, 'r') as f_key, open(ct_file, 'r') as f_ct:
        # Dùng zip() để lấy từng dòng của 3 file cùng một lúc
        for pt_line, key_line, ct_line in zip(f_pt, f_key, f_ct):
            pt = pt_line.strip()
            key = key_line.strip()
            expected_ct = ct_line.strip()
            
            # Bỏ qua các dòng trống hoặc comment
            if not pt or pt.startswith("//") or pt.startswith("#"):
                continue
            
            total_count += 1
            is_pass = send_and_verify(ser, pt, key, expected_ct, test_name=f"Vector {total_count}")
            if is_pass:
                pass_count += 1

    print(f"\n[KẾT QUẢ TEST] Hoàn thành: {pass_count}/{total_count} vectors PASS.")

def main():
    try:
        print(f"Đang mở cổng {COM_PORT} ở tốc độ {BAUD_RATE} baud...")
        ser = serial.Serial(port=COM_PORT, baudrate=BAUD_RATE, timeout=2)
        print("Kết nối UART thành công!\n")

        # 1. Chạy 4 Vector Chuẩn
        print("--- BẮT ĐẦU TEST 4 VECTOR CHUẨN ---")
        for i, vec in enumerate(STANDARD_VECTORS, 1):
            send_and_verify(ser, vec["pt"], vec["key"], vec["expected_ct"], test_name=f"Standard {i}")

        # 2. Chạy hàng loạt Vector Ngẫu Nhiên từ 3 file .mem riêng biệt
        test_separate_files(ser, pt_file="pt.mem", key_file="key.mem", ct_file="ct.mem")

        ser.close()
        print("\nĐã đóng kết nối UART.")

    except serial.SerialException as e:
        print(f"\n[LỖI] Không thể mở kết nối UART: {e}")
        print("-> Kiểm tra cáp cắm, cổng COM, hoặc đảm bảo phần mềm khác không chiếm dụng.")

if __name__ == '__main__':
    main()