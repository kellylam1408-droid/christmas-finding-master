# Christmas – Finding Master Game

Website đơn giản gồm:
- Employee: nhập Employee ID để xem vai trò Player / Game Master.
- Master: nếu được phân công game, xem tên game và nội dung hướng dẫn đã cấu hình.
- Admin: đăng nhập bằng tài khoản Supabase Auth để tạo, đăng, ẩn hoặc xóa thông báo.
- Admin có thể gửi thông báo cho tất cả nhân viên, riêng Master hoặc riêng Player.

## A. Chuẩn bị Supabase (làm một lần)

1. Mở Supabase Project đang dùng.
2. Vào **SQL Editor → New query**.
3. Mở file `supabase/setup.sql`, copy toàn bộ và chạy.
4. Nếu báo lỗi `column mg.instructions does not exist`, đừng chạy đi chạy lại. Kiểm tra tên cột hướng dẫn thực tế trong `mini_games`, sau đó thay `mg.instructions` bằng tên cột đúng và chạy lại phần function.

Lưu ý: script này không random lại vai trò, không xóa dữ liệu nhân viên và không thay đổi các bảng game hiện có. Script tạo thêm một bảng `game_announcements`.

## B. Kết nối website với Supabase

1. Trong Supabase vào **Project Settings → API**.
2. Copy **Project URL** và **anon / publishable key**.
3. Mở `index.html` bằng Notepad hoặc VS Code.
4. Tìm hai dòng:
   - `YOUR_SUPABASE_PROJECT_URL`
   - `YOUR_SUPABASE_ANON_KEY`
5. Thay bằng URL và anon/publishable key của project. Không dùng `service_role` key.

## C. Đưa website lên GitHub

1. Tạo tài khoản tại https://github.com nếu chưa có.
2. Chọn **New repository**.
3. Đặt tên `christmas-finding-master`.
4. Chọn **Public** (hoặc Private nếu công ty yêu cầu), sau đó Create repository.
5. Trong repository chọn **Add file → Upload files**.
6. Upload `index.html`, `README.md` và thư mục `supabase` (chứa `setup.sql`).
7. Chọn **Commit changes**.

## D. Tạo link website bằng Vercel

1. Tạo tài khoản tại https://vercel.com bằng GitHub.
2. Chọn **Add New → Project**.
3. Import repository `christmas-finding-master`.
4. Framework Preset chọn **Other**; Build Command và Output Directory để trống nếu được hỏi.
5. Chọn **Deploy**.
6. Sau khi deploy thành công, Vercel tạo link dạng `https://christmas-finding-master.vercel.app`.

Khi sửa `index.html` trên GitHub và Commit, Vercel sẽ tự deploy phiên bản mới.

## E. Kiểm tra trước khi gửi link nhân viên

- Nhân viên nhập đúng Employee ID → hiển thị vai trò.
- Employee ID không có trong danh sách → báo không tìm thấy.
- Master được gán game → hiển thị tên game và hướng dẫn.
- Admin đăng nhập → tạo thông báo audience All / Master / Player.
- Mở website bằng cửa sổ ẩn danh để kiểm tra giao diện nhân viên.

## Bảo mật cần biết

- `anon/publishable key` được thiết kế để dùng trên frontend; không bao giờ đưa `service_role` key vào `index.html`.
- Admin thao tác ghi dữ liệu được kiểm soát bằng Supabase Auth và hàm `is_super_admin()` hiện có.
- Employee ID không phải mật khẩu. Bản MVP này dùng Employee ID để tra cứu vai trò, vì vậy người biết Employee ID của người khác có thể tra cứu kết quả. Nếu vai trò Master cần được giữ bí mật tuyệt đối, cần thêm mã truy cập cá nhân hoặc cơ chế xác thực trước ngày tổ chức.
- Bản hiện tại tập trung vào random role, xem hướng dẫn và thông báo. Chức năng ghi nhận người thắng / tự trừ quà sẽ bổ sung sau khi xác nhận chính xác cấu trúc các cột `winners` và `gifts`, tránh ghi sai dữ liệu đang có.
