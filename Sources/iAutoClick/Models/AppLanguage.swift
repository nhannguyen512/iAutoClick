import Foundation

enum AppLanguage: String, CaseIterable, Identifiable {
    case english
    case vietnamese

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .english: "English"
        case .vietnamese: "Tiếng Việt"
        }
    }

    func displayName(in language: AppLanguage) -> String {
        switch self {
        case .english: language.text("English")
        case .vietnamese: language.text("Vietnamese")
        }
    }

    var shortName: String {
        switch self {
        case .english: "EN"
        case .vietnamese: "VI"
        }
    }

    func text(_ key: String) -> String {
        guard self == .vietnamese else { return key }
        return VietnameseStrings.values[key] ?? key
    }
}

private enum VietnameseStrings {
    static let values: [String: String] = [
        "Simple": "Đơn giản",
        "Multi-point": "Đa điểm",
        "Recorder": "Ghi macro",
        "Image Targets": "Mục tiêu ảnh",
        "Permissions": "Quyền truy cập",
        "Hotkeys": "Phím tắt",
        "Language": "Ngôn ngữ",
        "About": "Giới thiệu",
        "Start fast": "Bắt đầu nhanh",
        "Ordered actions": "Chuỗi thao tác",
        "Capture clicks": "Ghi thao tác click",
        "Visual triggers": "Kích hoạt bằng hình ảnh",
        "macOS access": "Quyền macOS",
        "Custom shortcuts": "Tùy chỉnh phím",
        "Vietnamese support": "Hỗ trợ tiếng Việt",
        "Author info": "Thông tin tác giả",
        "Modes": "Chế độ",
        "Run mode": "Chế độ chạy",
        "Start": "Bắt đầu",
        "Stop": "Dừng",
        "Start Automation": "Bắt đầu tự động",
        "Stop Automation": "Dừng tự động",
        "Use Pointer": "Lấy vị trí chuột",
        "Show Window": "Hiện cửa sổ",
        "Quit": "Thoát",
        "Simple click": "Click đơn giản",
        "One target, one interval, with an easy pointer picker.": "Một mục tiêu, một khoảng nghỉ, chọn vị trí rất nhanh.",
        "Target": "Mục tiêu",
        "Crosshair": "Ống ngắm",
        "Speed": "Tốc độ",
        "Interval": "Khoảng nghỉ",
        "Mouse behavior": "Hành vi chuột",
        "Return mouse after each click": "Trả chuột về vị trí cũ sau mỗi click",
        "The app still uses the real cursor, but it moves it back to where it was before clicking.": "App vẫn dùng con trỏ thật, nhưng sẽ đưa chuột về lại vị trí trước khi click.",
        "Multi-point script": "Kịch bản đa điểm",
        "Run ordered click points with per-step waits and click counts.": "Chạy các điểm click theo thứ tự, có thời gian chờ và số lần click riêng.",
        "Add Pointer": "Thêm vị trí chuột",
        "Add Crosshair": "Thêm bằng ống ngắm",
        "Loop": "Lặp lại",
        "Name": "Tên",
        "Clicks %d": "Click %d lần",
        "Wait %d ms": "Chờ %d ms",
        "Capture global clicks and key presses, then replay them with the same timing.": "Ghi click và phím toàn cục, rồi phát lại theo đúng nhịp thời gian.",
        "Record": "Ghi",
        "Stop Recording": "Dừng ghi",
        "Clear": "Xóa",
        "Clear all": "Xóa tất cả",
        "Delete point": "Xóa điểm",
        "Point removed.": "Đã xóa điểm.",
        "All points cleared.": "Đã xóa tất cả điểm.",
        "Loop replay": "Lặp phát lại",
        "Left click": "Click trái",
        "Right click": "Click phải",
        "Key %d": "Phím %d",
        "Image targets": "Mục tiêu ảnh",
        "A prepared workspace for visual triggers in permitted apps.": "Không gian chuẩn bị cho kích hoạt bằng hình ảnh trong ứng dụng được phép.",
        "Template matching is intentionally not wired to hidden game automation.": "Nhận diện mẫu không được nối vào tự động hóa game ẩn.",
        "This app keeps visual automation transparent: add screenshots or target templates only for apps and workflows where automation is allowed. macOS screen capture also requires separate Screen Recording permission before live matching can run.": "Ứng dụng giữ tự động hóa hình ảnh ở trạng thái minh bạch: chỉ thêm ảnh chụp hoặc mẫu mục tiêu cho ứng dụng và quy trình được phép tự động hóa. macOS cũng cần quyền Screen Recording riêng trước khi nhận diện trực tiếp.",
        "Add Template": "Thêm mẫu",
        "Test Match": "Thử nhận diện",
        "Roadmap": "Lộ trình",
        "Screen capture permission": "Quyền chụp màn hình",
        "Guide users through macOS Screen Recording before reading pixels.": "Hướng dẫn người dùng cấp quyền Screen Recording trước khi đọc pixel.",
        "Template library": "Thư viện mẫu",
        "Store named target images and match thresholds.": "Lưu ảnh mục tiêu có tên và ngưỡng nhận diện.",
        "Allowed-use guardrails": "Giới hạn sử dụng được phép",
        "Keep triggers visible, user-owned, and easy to stop.": "Giữ kích hoạt dễ thấy, do người dùng kiểm soát, và dễ dừng.",
        "macOS permissions": "Quyền macOS",
        "Accessibility is required before macOS allows synthetic mouse and keyboard events.": "Cần quyền Accessibility trước khi macOS cho phép tạo sự kiện chuột và bàn phím.",
        "Request Access": "Yêu cầu quyền",
        "Press the button below so macOS can show the Accessibility permission prompt.": "Bấm nút bên dưới để macOS hiển thị yêu cầu cấp quyền Accessibility.",
        "Open System Settings": "Mở Cài đặt hệ thống",
        "Go to Privacy & Security > Accessibility, then enable iAutoClick.": "Vào Privacy & Security > Accessibility, rồi bật iAutoClick.",
        "Refresh": "Làm mới",
        "Return here and refresh the status. Restart the app if macOS keeps the old permission state cached.": "Quay lại đây và làm mới trạng thái. Khởi động lại app nếu macOS vẫn giữ trạng thái quyền cũ.",
        "Return here and refresh the status. If macOS keeps the old permission state cached, quit and reopen this app.": "Quay lại đây và làm mới trạng thái. Nếu macOS vẫn giữ trạng thái quyền cũ, hãy thoát rồi mở lại ứng dụng.",
        "Open Settings": "Mở Cài đặt",
        "Accessibility access is enabled": "Đã bật quyền Accessibility",
        "Accessibility access is required": "Cần quyền Accessibility",
        "Accessibility permission is not active. Open Permissions and grant it once.": "Quyền Accessibility chưa hoạt động. Mở mục Quyền truy cập và cấp quyền một lần.",
        "The click engine can post input events.": "Bộ click có thể gửi sự kiện nhập liệu.",
        "macOS blocks automated input until you grant access.": "macOS sẽ chặn nhập liệu tự động cho đến khi bạn cấp quyền.",
        "Fix": "Sửa",
        "Running": "Đang chạy",
        "Idle": "Đang nghỉ",
        "Ready": "Sẵn sàng",
        "Finished.": "Đã hoàn tất.",
        "macOS may ask you to grant Accessibility access.": "macOS có thể yêu cầu bạn cấp quyền Accessibility.",
        "Simple click is running.": "Click đơn giản đang chạy.",
        "Multi-point script is running.": "Kịch bản đa điểm đang chạy.",
        "Recorded macro is running.": "Macro đã ghi đang chạy.",
        "Stopped.": "Đã dừng.",
        "Target set to %d, %d.": "Đã đặt mục tiêu tại %d, %d.",
        "Target set from crosshair.": "Đã đặt mục tiêu bằng ống ngắm.",
        "Added point %d at %d, %d.": "Đã thêm điểm %d tại %d, %d.",
        "Recording started.": "Đã bắt đầu ghi.",
        "Recording stopped.": "Đã dừng ghi.",
        "Hotkey": "Phím tắt",
        "Point captured": "Đã lấy tọa độ",
        "Global hotkeys": "Phím tắt toàn cục",
        "Start / Stop": "Bắt đầu / Dừng",
        "Capture current mode point": "Lấy điểm theo chế độ hiện tại",
        "Add multi-point target": "Thêm điểm đa điểm",
        "Record / Stop recorder": "Ghi / Dừng ghi",
        "Quit app": "Thoát hẳn app",
        "Toggle the selected run mode while another app is focused.": "Bật/tắt chế độ đang chọn khi bạn đang ở ứng dụng khác.",
        "Simple mode replaces the target; multi-point mode appends a new point.": "Chế độ đơn giản sẽ thay mục tiêu; chế độ đa điểm sẽ thêm điểm mới.",
        "Always appends the current mouse position to the multi-point list.": "Luôn thêm vị trí chuột hiện tại vào danh sách đa điểm.",
        "Starts or stops the macro recorder without opening the app.": "Bật hoặc dừng ghi macro mà không cần mở ứng dụng.",
        "Emergency exit if a shortcut collides or the app keeps running.": "Cửa thoát dự phòng nếu phím tắt bị trùng hoặc app vẫn đang chạy.",
        "Customize shortcuts that work while another app is focused.": "Tùy chỉnh phím tắt hoạt động khi bạn đang ở ứng dụng khác.",
        "Reset defaults": "Khôi phục mặc định",
        "Cancel": "Hủy",
        "Change": "Đổi",
        "Press shortcut...": "Bấm phím tắt...",
        "Press a new shortcut for %@.": "Bấm phím tắt mới cho %@.",
        "Hotkeys reset.": "Đã khôi phục phím tắt mặc định.",
        "Shortcut needs at least one modifier and one supported key.": "Phím tắt cần ít nhất một phím bổ trợ và một phím được hỗ trợ.",
        "Shortcut already used by %@.": "Phím tắt này đã dùng cho %@.",
        "Shortcut set to %@.": "Đã đặt phím tắt thành %@.",
        "Tip: avoid macOS system shortcuts such as Command-Space or Option-Command-Space. Control-Option-Shift combos are less likely to collide.": "Gợi ý: tránh phím tắt hệ thống macOS như Command-Space hoặc Option-Command-Space. Các tổ hợp Control-Option-Shift thường ít bị trùng hơn.",
        "App language": "Ngôn ngữ ứng dụng",
        "Choose how iAutoClick labels menus, buttons, and guidance screens.": "Chọn cách iAutoClick hiển thị menu, nút bấm và màn hình hướng dẫn.",
        "Display language": "Ngôn ngữ hiển thị",
        "Changes apply immediately.": "Thay đổi có hiệu lực ngay.",
        "Preview": "Xem trước",
        "About iAutoClick": "Giới thiệu iAutoClick",
        "Application and author information.": "Thông tin ứng dụng và tác giả.",
        "Author": "Tác giả",
        "Phone": "Số điện thoại",
        "Vietnamese": "Tiếng Việt",
        "English": "Tiếng Anh"
    ]
}
