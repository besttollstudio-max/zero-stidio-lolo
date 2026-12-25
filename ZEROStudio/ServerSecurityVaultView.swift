import SwiftUI

enum ServerSecGroup: String, CaseIterable, Identifiable {
    case all      = "all"
    case waf      = "waf"
    case auth     = "auth"
    case api      = "api"
    case device   = "device"
    case database = "database"
    case network  = "network"
    case payment  = "payment"
    case audit    = "audit"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all:      return "Tất cả (120)"
        case .waf:      return "WAF · DDoS"
        case .auth:     return "Zero Trust"
        case .api:      return "API · Rate"
        case .device:   return "HWID · Anti-Crack"
        case .database: return "DB · Mã Hóa"
        case .network:  return "VPN · Mạng"
        case .payment:  return "Anti-Fraud"
        case .audit:    return "Log · Phản Ứng"
        }
    }

    var icon: String {
        switch self {
        case .all:      return "shield.fill"
        case .waf:      return "flame.fill"
        case .auth:     return "lock.shield.fill"
        case .api:      return "network"
        case .device:   return "iphone"
        case .database: return "cylinder.split.1x2.fill"
        case .network:  return "globe"
        case .payment:  return "creditcard.fill"
        case .audit:    return "bell.badge.fill"
        }
    }
}

struct ServerSecControl: Identifiable {
    let id: String
    let code: String
    let title: String
    let detail: String
    let group: ServerSecGroup
    let level: String
    let defaultOn: Bool
}

enum ServerSecurityCatalog {
    static let all: [ServerSecControl] = [
        // 1. WAF & CHỐNG DDoS (15)
        ServerSecControl(id: "waf_01", code: "WAF-01", title: "Tường lửa WAF Layer 7", detail: "Lọc mọi request HTTP/HTTPS độc hại trước khi vào API", group: .waf, level: "CORE", defaultOn: true),
        ServerSecControl(id: "waf_02", code: "WAF-02", title: "Chống SYN Flood TCP", detail: "Kích hoạt SYN Cookies ngăn nghẽn kết nối nửa mở", group: .waf, level: "CORE", defaultOn: true),
        ServerSecControl(id: "waf_03", code: "WAF-03", title: "Chống HTTP Flood L7", detail: "Chặn luồng request dồn dập vượt ngưỡng giây", group: .waf, level: "CORE", defaultOn: true),
        ServerSecControl(id: "waf_04", code: "WAF-04", title: "Chống Slowloris Timeout", detail: "Tự ngắt kết nối giữ socket chậm bất thường", group: .waf, level: "CORE", defaultOn: true),
        ServerSecControl(id: "waf_05", code: "WAF-05", title: "Chế độ Under Attack", detail: "Bật lớp kiểm tra thách thức toàn server khi bị DDoS", group: .waf, level: "STRICT", defaultOn: false),
        ServerSecControl(id: "waf_06", code: "WAF-06", title: "JS Challenge chống Bot", detail: "Xác minh trình duyệt thật trước khi mở API công khai", group: .waf, level: "PRO", defaultOn: true),
        ServerSecControl(id: "waf_07", code: "WAF-07", title: "Chặn Botnet & Scraper", detail: "Nhận diện dấu vân tay JA3 của tool cào dữ liệu", group: .waf, level: "PRO", defaultOn: true),
        ServerSecControl(id: "waf_08", code: "WAF-08", title: "Lọc SQL Injection (SQLi)", detail: "Chặn mọi chuỗi UNION, OR 1=1, DROP trong tham số", group: .waf, level: "CORE", defaultOn: true),
        ServerSecControl(id: "waf_09", code: "WAF-09", title: "Lọc XSS Cross-Site", detail: "Tẩy sạch thẻ script và mã độc chèn vào dữ liệu", group: .waf, level: "CORE", defaultOn: true),
        ServerSecControl(id: "waf_10", code: "WAF-10", title: "Chặn Path Traversal", detail: "Ngăn truy cập đường dẫn ../ đọc tệp hệ thống", group: .waf, level: "CORE", defaultOn: true),
        ServerSecControl(id: "waf_11", code: "WAF-11", title: "Lọc Command Injection", detail: "Chặn ký tự thực thi lệnh shell trong input", group: .waf, level: "CORE", defaultOn: true),
        ServerSecControl(id: "waf_12", code: "WAF-12", title: "Chặn XML / XXE Attack", detail: "Vô hiệu hóa thực thể ngoài trong payload XML", group: .waf, level: "PRO", defaultOn: true),
        ServerSecControl(id: "waf_13", code: "WAF-13", title: "Giới hạn kích thước Body", detail: "Từ chối gói tin quá 2MB chống tràn RAM", group: .waf, level: "CORE", defaultOn: true),
        ServerSecControl(id: "waf_14", code: "WAF-14", title: "Chặn User-Agent rỗng", detail: "Loại bỏ request từ script tự chế thiếu header chuẩn", group: .waf, level: "PRO", defaultOn: true),
        ServerSecControl(id: "waf_15", code: "WAF-15", title: "Tự động cô lập IP tấn công", detail: "Đưa IP vi phạm 5 lần vào Blacklist 24 giờ", group: .waf, level: "PRO", defaultOn: true),

        // 2. XÁC THỰC & ZERO TRUST (15)
        ServerSecControl(id: "auth_01", code: "ZT-01", title: "Kiến trúc Zero Trust nội bộ", detail: "Xác thực mọi request kể cả giữa các microservice", group: .auth, level: "CORE", defaultOn: true),
        ServerSecControl(id: "auth_02", code: "ZT-02", title: "Bắt buộc 2FA tài khoản Admin", detail: "Yêu cầu mã TOTP 6 số khi truy cập trang quản trị", group: .auth, level: "CORE", defaultOn: true),
        ServerSecControl(id: "auth_03", code: "ZT-03", title: "Xác thực Passkey / Face ID", detail: "Khóa sinh trắc học cho lệnh nhạy cảm trên iPhone", group: .auth, level: "PRO", defaultOn: true),
        ServerSecControl(id: "auth_04", code: "ZT-04", title: "Khóa Brute-Force đăng nhập", detail: "Tạm khóa 15 phút sau 5 lần nhập sai mật khẩu", group: .auth, level: "CORE", defaultOn: true),
        ServerSecControl(id: "auth_05", code: "ZT-05", title: "Xoay vòng Refresh Token", detail: "Cấp mới token mỗi phiên và hủy token cũ ngay", group: .auth, level: "CORE", defaultOn: true),
        ServerSecControl(id: "auth_06", code: "ZT-06", title: "Chữ ký JWT EdDSA / RS256", detail: "Dùng cặp khóa bất đối xứng thay vì chuỗi bí mật tĩnh", group: .auth, level: "PRO", defaultOn: true),
        ServerSecControl(id: "auth_07", code: "ZT-07", title: "Giới hạn 1 phiên / tài khoản", detail: "Đăng nhập máy mới tự đá phiên máy cũ ra ngay", group: .auth, level: "STRICT", defaultOn: false),
        ServerSecControl(id: "auth_08", code: "ZT-08", title: "Hết hạn phiên không hoạt động", detail: "Tự đăng xuất phiên Admin sau 30 phút nhàn rỗi", group: .auth, level: "PRO", defaultOn: true),
        ServerSecControl(id: "auth_09", code: "ZT-09", title: "Thu hồi phiên tức thì (Revoke)", detail: "Danh sách đen JWT theo thời gian thực trên Redis", group: .auth, level: "CORE", defaultOn: true),
        ServerSecControl(id: "auth_10", code: "ZT-10", title: "Bắt buộc xác minh Email", detail: "Chặn tài khoản chưa xác thực Email sử dụng dịch vụ", group: .auth, level: "PRO", defaultOn: true),
        ServerSecControl(id: "auth_11", code: "ZT-11", title: "Chống spam gửi mã OTP", detail: "Giới hạn tối đa 3 mã OTP / SĐT mỗi 10 phút", group: .auth, level: "CORE", defaultOn: true),
        ServerSecControl(id: "auth_12", code: "ZT-12", title: "Chống Credential Stuffing", detail: "Phát hiện thử danh sách tài khoản rò rỉ hàng loạt", group: .auth, level: "PRO", defaultOn: true),
        ServerSecControl(id: "auth_13", code: "ZT-13", title: "IP Whitelist riêng cho Admin", detail: "Chỉ cho phép IP đã duyệt truy cập cổng /admin", group: .auth, level: "STRICT", defaultOn: false),
        ServerSecControl(id: "auth_14", code: "ZT-14", title: "Băm mật khẩu Argon2id", detail: "Chống giải mã GPU cho toàn bộ mật khẩu người dùng", group: .auth, level: "CORE", defaultOn: true),
        ServerSecControl(id: "auth_15", code: "ZT-15", title: "Kiểm tra mật khẩu yếu", detail: "Từ chối mật khẩu phổ biến dưới 8 ký tự khi đăng ký", group: .auth, level: "CORE", defaultOn: true),

        // 3. API & GIỚI HẠN TỐC ĐỘ (15)
        ServerSecControl(id: "api_01", code: "API-01", title: "Rate Limit toàn cục (600/p)", detail: "Điều tiết tổng lưu lượng bảo vệ CPU backend", group: .api, level: "CORE", defaultOn: true),
        ServerSecControl(id: "api_02", code: "API-02", title: "Rate Limit theo từng UID", detail: "Chặn 1 tài khoản khách spam gọi API liên tục", group: .api, level: "CORE", defaultOn: true),
        ServerSecControl(id: "api_03", code: "API-03", title: "Rate Limit theo từng IP", detail: "Giới hạn 60 request/phút trên mỗi IP truy cập", group: .api, level: "CORE", defaultOn: true),
        ServerSecControl(id: "api_04", code: "API-04", title: "Chữ ký HMAC-SHA256 Request", detail: "Ký từng yêu cầu từ app khách chống giả mạo body", group: .api, level: "PRO", defaultOn: true),
        ServerSecControl(id: "api_05", code: "API-05", title: "Chống Replay Attack (Nonce)", detail: "Mỗi request mang mã Nonce dùng đúng 1 lần duy nhất", group: .api, level: "PRO", defaultOn: true),
        ServerSecControl(id: "api_06", code: "API-06", title: "Kiểm tra Timestamp ±30s", detail: "Từ chối gói tin bị chụp lại và gửi trễ quá 30 giây", group: .api, level: "PRO", defaultOn: true),
        ServerSecControl(id: "api_07", code: "API-07", title: "Khóa CORS miền chính chủ", detail: "Chỉ chấp nhận tên miền của hệ thống gọi trình duyệt", group: .api, level: "CORE", defaultOn: true),
        ServerSecControl(id: "api_08", code: "API-08", title: "Ẩn Header máy chủ (X-Powered)", detail: "Xóa dấu vết phiên bản Nginx/Python/Node khỏi phản hồi", group: .api, level: "CORE", defaultOn: true),
        ServerSecControl(id: "api_09", code: "API-09", title: "Chống lạm dụng truy vấn sâu", detail: "Giới hạn phân trang tối đa 100 bản ghi/lần", group: .api, level: "CORE", defaultOn: true),
        ServerSecControl(id: "api_10", code: "API-10", title: "Chặn gọi hàng loạt Batch API", detail: "Tắt endpoint xử lý mảng lớn chống nghẽn DB", group: .api, level: "PRO", defaultOn: true),
        ServerSecControl(id: "api_11", code: "API-11", title: "Xác thực chữ ký Webhook", detail: "Kiểm tra secret header từ đối tác nạp tiền & GitHub", group: .api, level: "CORE", defaultOn: true),
        ServerSecControl(id: "api_12", code: "API-12", title: "Phân quyền Scope cho API Key", detail: "Tách riêng key đọc dữ liệu và key ghi/xóa hệ thống", group: .api, level: "PRO", defaultOn: true),
        ServerSecControl(id: "api_13", code: "API-13", title: "Tự động hết hạn API Key", detail: "Yêu cầu tạo lại khóa tích hợp mỗi 90 ngày", group: .api, level: "STRICT", defaultOn: false),
        ServerSecControl(id: "api_14", code: "API-14", title: "Chống HTTP Parameter Pollution", detail: "Loại bỏ tham số trùng tên gây lệch logic kiểm tra", group: .api, level: "PRO", defaultOn: true),
        ServerSecControl(id: "api_15", code: "API-15", title: "Kiểm duyệt chặt JSON Schema", detail: "Từ chối ngay mọi trường dữ liệu thừa không khai báo", group: .api, level: "CORE", defaultOn: true),

        // 4. THIẾT BỊ, HWID & CHỐNG CRACK (15)
        ServerSecControl(id: "dev_01", code: "DEV-01", title: "Khóa UUID / HWID máy thật", detail: "Gắn phiên tài khoản với mã phần cứng thiết bị iOS", group: .device, level: "CORE", defaultOn: true),
        ServerSecControl(id: "dev_02", code: "DEV-02", title: "Phát hiện iPhone Jailbreak", detail: "Cảnh báo và chặn máy can thiệp hệ thống (Cydia/Dopamine)", group: .device, level: "PRO", defaultOn: true),
        ServerSecControl(id: "dev_03", code: "DEV-03", title: "Chống Frida / Substrate Hook", detail: "Ngắt kết nối ngay khi phát hiện công cụ chèn mã động", group: .device, level: "PRO", defaultOn: true),
        ServerSecControl(id: "dev_04", code: "DEV-04", title: "Chống Debugger đính kèm", detail: "Từ chối tiến trình chạy dưới trình gỡ lỗi LLDB", group: .device, level: "PRO", defaultOn: true),
        ServerSecControl(id: "dev_05", code: "DEV-05", title: "Chặn máy ảo Emulator", detail: "Chỉ cho phép điện thoại thật kết nối cổng dịch vụ", group: .device, level: "PRO", defaultOn: true),
        ServerSecControl(id: "dev_06", code: "DEV-06", title: "SSL Pinning chống bắt gói", detail: "Ghim chứng chỉ server chống giải mã lưu lượng", group: .device, level: "CORE", defaultOn: true),
        ServerSecControl(id: "dev_07", code: "DEV-07", title: "Chống Charles / Proxyman MITM", detail: "Phát hiện proxy cục bộ đang nghe lén API app khách", group: .device, level: "CORE", defaultOn: true),
        ServerSecControl(id: "dev_08", code: "DEV-08", title: "Kiểm tra toàn vẹn mã IPA", detail: "Đối chiếu hash mã nhị phân chống chỉnh sửa file app", group: .device, level: "PRO", defaultOn: true),
        ServerSecControl(id: "dev_09", code: "DEV-09", title: "Khóa đúng Bundle ID gốc", detail: "Từ chối token từ bản app bị đổi Bundle ID", group: .device, level: "STRICT", defaultOn: false),
        ServerSecControl(id: "dev_10", code: "DEV-10", title: "Phát hiện nhân bản nhiều App", detail: "Ngăn chạy nhiều bản clone để cày ưu đãi/spam", group: .device, level: "PRO", defaultOn: true),
        ServerSecControl(id: "dev_11", code: "DEV-11", title: "Giới hạn 1 tài khoản / 1 máy", detail: "Chặn tạo nhiều tài khoản phụ trên cùng 1 UUID", group: .device, level: "STRICT", defaultOn: false),
        ServerSecControl(id: "dev_12", code: "DEV-12", title: "Tự khóa khi đổi máy lạ", detail: "Yêu cầu duyệt lại thiết bị khi phát hiện UUID mới", group: .device, level: "PRO", defaultOn: true),
        ServerSecControl(id: "dev_13", code: "DEV-13", title: "Xác thực Apple App Attest", detail: "Kiểm chứng chứng thư phần cứng chính hãng Apple", group: .device, level: "PRO", defaultOn: true),
        ServerSecControl(id: "dev_14", code: "DEV-14", title: "Chống Auto-Clicker & Macro", detail: "Phát hiện nhịp bấm đều bất thường từ tool tự động", group: .device, level: "PRO", defaultOn: true),
        ServerSecControl(id: "dev_15", code: "DEV-15", title: "Mã hóa chuỗi nhạy cảm RAM", detail: "Ẩn endpoint và key trong bộ nhớ khi chạy app", group: .device, level: "CORE", defaultOn: true),

        // 5. DATABASE & MÃ HÓA DỮ LIỆU (15)
        ServerSecControl(id: "db_01", code: "DB-01", title: "Mã hóa đĩa AES-256-GCM", detail: "Bảo vệ toàn bộ dữ liệu PostgreSQL ở trạng thái nghỉ", group: .database, level: "CORE", defaultOn: true),
        ServerSecControl(id: "db_02", code: "DB-02", title: "Bắt buộc TLS 1.3 kết nối DB", detail: "Từ chối mọi kết nối cơ sở dữ liệu không mã hóa SSL", group: .database, level: "CORE", defaultOn: true),
        ServerSecControl(id: "db_03", code: "DB-03", title: "Row Level Security (RLS)", detail: "Phân tách dữ liệu từng khách hàng ở cấp độ dòng", group: .database, level: "CORE", defaultOn: true),
        ServerSecControl(id: "db_04", code: "DB-04", title: "Tách quyền Read-Only Replica", detail: "Chạy báo cáo thống kê trên bản sao chống khóa bảng", group: .database, level: "PRO", defaultOn: true),
        ServerSecControl(id: "db_05", code: "DB-05", title: "Chống truy vấn Full Table Scan", detail: "Tự hủy câu SQL chạy quá 5 giây bảo vệ DB", group: .database, level: "PRO", defaultOn: true),
        ServerSecControl(id: "db_06", code: "DB-06", title: "Giới hạn Pool kết nối (50)", detail: "Ngăn quá tải kết nối gây sập Neon PostgreSQL", group: .database, level: "CORE", defaultOn: true),
        ServerSecControl(id: "db_07", code: "DB-07", title: "Che mờ dữ liệu nhạy cảm PII", detail: "Tự động che Email/SĐT trong bản log xuất ra ngoài", group: .database, level: "CORE", defaultOn: true),
        ServerSecControl(id: "db_08", code: "DB-08", title: "Mã hóa cột nhạy cảm E2E", detail: "Mã hóa riêng thông tin khóa & mật khẩu trong cột", group: .database, level: "PRO", defaultOn: true),
        ServerSecControl(id: "db_09", code: "DB-09", title: "Auto Snapshot mỗi 6 giờ", detail: "Sao lưu tự động toàn bộ cơ sở dữ liệu sang vùng phụ", group: .database, level: "CORE", defaultOn: true),
        ServerSecControl(id: "db_10", code: "DB-10", title: "Khôi phục từng giây (PITR)", detail: "Cho phép tua ngược DB về bất kỳ phút nào trong 7 ngày", group: .database, level: "PRO", defaultOn: true),
        ServerSecControl(id: "db_11", code: "DB-11", title: "Khóa chống xóa bảng (Drop Guard)", detail: "Chặn mọi lệnh DROP TABLE / TRUNCATE ngoài lịch", group: .database, level: "CORE", defaultOn: true),
        ServerSecControl(id: "db_12", code: "DB-12", title: "Nhật ký truy vấn SQL chậm", detail: "Ghi nhận tự động các lệnh truy vấn trên 500ms", group: .database, level: "CORE", defaultOn: true),
        ServerSecControl(id: "db_13", code: "DB-13", title: "Quét rò rỉ Secret tự động", detail: "Cảnh báo nếu có token hoặc key lưu dạng văn bản thô", group: .database, level: "PRO", defaultOn: true),
        ServerSecControl(id: "db_14", code: "DB-14", title: "Cô lập mạng VPC Private DB", detail: "Đóng cổng công khai, chỉ mở nội bộ cho API Server", group: .database, level: "CORE", defaultOn: true),
        ServerSecControl(id: "db_15", code: "DB-15", title: "Chứng chỉ hai chiều mTLS DB", detail: "Xác thực chứng thư số hai chiều giữa API và Database", group: .database, level: "STRICT", defaultOn: false),

        // 6. MẠNG, PROXY & CHẶN VPN (15)
        ServerSecControl(id: "net_01", code: "NET-01", title: "Chặn kết nối VPN ẩn danh", detail: "Phát hiện và từ chối IP từ các nhà cung cấp VPN", group: .network, level: "STRICT", defaultOn: false),
        ServerSecControl(id: "net_02", code: "NET-02", title: "Chặn Proxy dân cư & SOCKS5", detail: "Lọc lưu lượng qua mạng proxy dùng để tạo nick ảo", group: .network, level: "PRO", defaultOn: true),
        ServerSecControl(id: "net_03", code: "NET-03", title: "Chặn nút thoát mạng Tor", detail: "Chặn 100% danh sách Tor Exit Nodes cập nhật mỗi giờ", group: .network, level: "CORE", defaultOn: true),
        ServerSecControl(id: "net_04", code: "NET-04", title: "Chặn IP Datacenter / VPS", detail: "Chặn request đến từ máy chủ AWS/GCP/DigitalOcean", group: .network, level: "PRO", defaultOn: true),
        ServerSecControl(id: "net_05", code: "NET-05", title: "Giới hạn Quốc gia (Geo-Block)", detail: "Chỉ mở cổng cho Việt Nam & các nước được duyệt", group: .network, level: "STRICT", defaultOn: false),
        ServerSecControl(id: "net_06", code: "NET-06", title: "Bảo vệ tên miền DNSSEC", detail: "Chống tấn công chuyển hướng giả mạo bản ghi DNS", group: .network, level: "CORE", defaultOn: true),
        ServerSecControl(id: "net_07", code: "NET-07", title: "Bắt buộc HTTPS HSTS Preload", detail: "Cấm hạ cấp kết nối xuống HTTP không mã hóa", group: .network, level: "CORE", defaultOn: true),
        ServerSecControl(id: "net_08", code: "NET-08", title: "Chặn quét cổng Port Scan", detail: "Khóa ngay IP dò tìm cổng mở trái phép trên Server", group: .network, level: "CORE", defaultOn: true),
        ServerSecControl(id: "net_09", code: "NET-09", title: "Mạng nội bộ WireGuard Mesh", detail: "Mã hóa đường truyền giữa các node worker & API", group: .network, level: "PRO", defaultOn: true),
        ServerSecControl(id: "net_10", code: "NET-10", title: "Giới hạn băng thông mỗi IP", detail: "Chống 1 kết nối tải tệp chiếm hết đường truyền", group: .network, level: "PRO", defaultOn: true),
        ServerSecControl(id: "net_11", code: "NET-11", title: "Chặn giả mạo nguồn IPv6", detail: "Kiểm tra dải IPv6 hợp lệ chống xoay dải spam", group: .network, level: "PRO", defaultOn: true),
        ServerSecControl(id: "net_12", code: "NET-12", title: "Kiểm tra Reverse DNS hợp lệ", detail: "Xác minh nguồn gốc đối tác webhook gọi vào hệ thống", group: .network, level: "PRO", defaultOn: true),
        ServerSecControl(id: "net_13", code: "NET-13", title: "Tường lửa chiều ra Egress", detail: "Chặn server tự ý kết nối tới IP lạ bên ngoài", group: .network, level: "CORE", defaultOn: true),
        ServerSecControl(id: "net_14", code: "NET-14", title: "Chống DNS & ARP Spoofing", detail: "Bảo vệ tầng mạng nội bộ khỏi nghe lén gói tin", group: .network, level: "CORE", defaultOn: true),
        ServerSecControl(id: "net_15", code: "NET-15", title: "Ẩn IP gốc sau Reverse Proxy", detail: "Không bao giờ lộ địa chỉ IP thật của máy chủ chính", group: .network, level: "CORE", defaultOn: true),

        // 7. THANH TOÁN & CHỐNG GIAN LẬN (15)
        ServerSecControl(id: "pay_01", code: "PAY-01", title: "Khóa giao dịch nguyên tử", detail: "Atomic Transaction chống lỗi trừ/cộng sai số dư", group: .payment, level: "CORE", defaultOn: true),
        ServerSecControl(id: "pay_02", code: "PAY-02", title: "Chống Double-Spend đồng thời", detail: "Khóa dòng số dư khi 2 lệnh bấm cùng 1 mili-giây", group: .payment, level: "CORE", defaultOn: true),
        ServerSecControl(id: "pay_03", code: "PAY-03", title: "Khóa Idempotency Key đơn hàng", detail: "Ngăn cộng tiền 2 lần khi mạng yếu gửi lại request", group: .payment, level: "CORE", defaultOn: true),
        ServerSecControl(id: "pay_04", code: "PAY-04", title: "Xác thực chữ ký Bank Webhook", detail: "Chỉ cộng tiền khi chữ ký VietQR/ngân hàng khớp 100%", group: .payment, level: "CORE", defaultOn: true),
        ServerSecControl(id: "pay_05", code: "PAY-05", title: "Giới hạn hạn mức nạp/rút ngày", detail: "Chặn biến động số dư bất thường vượt trần cài đặt", group: .payment, level: "PRO", defaultOn: true),
        ServerSecControl(id: "pay_06", code: "PAY-06", title: "Cảnh báo cộng tiền bất thường", detail: "Bắn thông báo khẩn cho Admin khi có nạp trên 50TR", group: .payment, level: "PRO", defaultOn: true),
        ServerSecControl(id: "pay_07", code: "PAY-07", title: "Chống bào khuyến mãi nick ảo", detail: "Kiểm tra trùng UUID/IP trước khi tặng thưởng nạp đầu", group: .payment, level: "PRO", defaultOn: true),
        ServerSecControl(id: "pay_08", code: "PAY-08", title: "Hoàn tiền nguyên tử Auto-Refund", detail: "Tự hoàn đúng số tiền khi đơn dịch vụ lỗi hệ thống", group: .payment, level: "CORE", defaultOn: true),
        ServerSecControl(id: "pay_09", code: "PAY-09", title: "Khóa rút tiền khi đổi thiết bị", detail: "Tạm giữ rút 24h nếu tài khoản mới đổi điện thoại lạ", group: .payment, level: "PRO", defaultOn: true),
        ServerSecControl(id: "pay_10", code: "PAY-10", title: "Chống trùng mã tham chiếu GD", detail: "Từ chối mã giao dịch ngân hàng đã từng xử lý", group: .payment, level: "CORE", defaultOn: true),
        ServerSecControl(id: "pay_11", code: "PAY-11", title: "Đóng băng số dư nghi vấn", detail: "Tự động đóng băng ví khi phát hiện thao tác gian lận", group: .payment, level: "PRO", defaultOn: true),
        ServerSecControl(id: "pay_12", code: "PAY-12", title: "Bắt buộc OTP giao dịch lớn", detail: "Yêu cầu xác thực bổ sung cho giao dịch trên 10TR", group: .payment, level: "PRO", defaultOn: true),
        ServerSecControl(id: "pay_13", code: "PAY-13", title: "Sổ cái biến động bất biến", detail: "Không cho phép sửa hoặc xóa lịch sử cộng/trừ tiền", group: .payment, level: "CORE", defaultOn: true),
        ServerSecControl(id: "pay_14", code: "PAY-14", title: "Đối soát tự động VietQR 24/7", detail: "Khớp chéo sao kê ngân hàng mỗi 5 phút phát hiện lệch", group: .payment, level: "PRO", defaultOn: true),
        ServerSecControl(id: "pay_15", code: "PAY-15", title: "Chặn spam tạo đơn giá 0đ", detail: "Kiểm tra giá dịch vụ dương trên server trước khi trừ ví", group: .payment, level: "CORE", defaultOn: true),

        // 8. GIÁM SÁT, LOG & TỰ PHẢN ỨNG (15)
        ServerSecControl(id: "aud_01", code: "SOC-01", title: "Audit Log bất biến Admin", detail: "Ghi rõ Ai · Lúc nào · Đổi mục gì trên toàn hệ thống", group: .audit, level: "CORE", defaultOn: true),
        ServerSecControl(id: "aud_02", code: "SOC-02", title: "Cảnh báo Telegram Realtime", detail: "Đẩy cảnh báo tức thì về nhóm Telegram của chủ Server", group: .audit, level: "PRO", defaultOn: true),
        ServerSecControl(id: "aud_03", code: "SOC-03", title: "Cảnh báo CPU / RAM > 85%", detail: "Tự gửi thông báo khi tài nguyên cụm node chạm ngưỡng", group: .audit, level: "CORE", defaultOn: true),
        ServerSecControl(id: "aud_04", code: "SOC-04", title: "Tự khóa IP lỗi 401/403 nhiều", detail: "Tự động chặn IP dò đường dẫn Admin sai liên tiếp", group: .audit, level: "CORE", defaultOn: true),
        ServerSecControl(id: "aud_05", code: "SOC-05", title: "Lưu vết đăng nhập thất bại", detail: "Ghi lại IP, UUID, tên máy mỗi lần nhập sai mật khẩu", group: .audit, level: "CORE", defaultOn: true),
        ServerSecControl(id: "aud_06", code: "SOC-06", title: "Phát hiện đăng nhập 2 nơi xa", detail: "Cảnh báo khi 1 tài khoản login ở 2 tỉnh trong 5 phút", group: .audit, level: "PRO", defaultOn: true),
        ServerSecControl(id: "aud_07", code: "SOC-07", title: "Quét lỗ hổng CVE hằng ngày", detail: "Kiểm tra tự động các thư viện backend cần vá bảo mật", group: .audit, level: "PRO", defaultOn: true),
        ServerSecControl(id: "aud_08", code: "SOC-08", title: "Cảnh báo đổi file cấu hình", detail: "Báo động ngay khi biến môi trường .env bị thay đổi", group: .audit, level: "CORE", defaultOn: true),
        ServerSecControl(id: "aud_09", code: "SOC-09", title: "Chế độ Read-Only khẩn cấp", detail: "Chuyển toàn server sang chỉ-đọc khi có sự cố lớn", group: .audit, level: "STRICT", defaultOn: false),
        ServerSecControl(id: "aud_10", code: "SOC-10", title: "Tự cô lập tài khoản bị hack", detail: "Khóa phiên & giữ số dư khi phát hiện hành vi chiếm đoạt", group: .audit, level: "PRO", defaultOn: true),
        ServerSecControl(id: "aud_11", code: "SOC-11", title: "Sao lưu Log lạnh 90 ngày", detail: "Nén và lưu trữ nhật ký điều tra an ninh dài hạn", group: .audit, level: "PRO", defaultOn: true),
        ServerSecControl(id: "aud_12", code: "SOC-12", title: "Đồng bộ thời gian NTP chuẩn", detail: "Giữ đồng hồ server chuẩn từng mili-giây cho OTP/HMAC", group: .audit, level: "CORE", defaultOn: true),
        ServerSecControl(id: "aud_13", code: "SOC-13", title: "Giám sát chứng chỉ SSL", detail: "Nhắc gia hạn chứng chỉ HTTPS trước 14 ngày hết hạn", group: .audit, level: "CORE", defaultOn: true),
        ServerSecControl(id: "aud_14", code: "SOC-14", title: "Cảnh báo dùng Admin Key lạ", detail: "Báo động nếu khóa quản trị được gọi từ IP chưa lưu", group: .audit, level: "CORE", defaultOn: true),
        ServerSecControl(id: "aud_15", code: "SOC-15", title: "Nút Panic Lockdown toàn Server", detail: "Ngắt toàn bộ truy cập công khai chỉ giữ kết nối Admin", group: .audit, level: "STRICT", defaultOn: false)
    ]

    static let defaultEnabledIds: Set<String> = Set(all.filter(\.defaultOn).map(\.id))
}

struct ServerSecurityVaultView: View {
    let theme: StudioThemePack
    let isPreviewMode: Bool

    @State private var selectedGroup: ServerSecGroup = .all
    @State private var searchText: String = ""
    @State private var enabledIds: Set<String> = ServerSecurityCatalog.defaultEnabledIds
    @State private var loaded: Bool = false

    private let persistKey = "zero_studio_server_security_120_v1"

    private var filteredControls: [ServerSecControl] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return ServerSecurityCatalog.all.filter { item in
            let matchGroup = (selectedGroup == .all) || (item.group == selectedGroup)
            let matchQuery = q.isEmpty
                || item.title.lowercased().contains(q)
                || item.detail.lowercased().contains(q)
                || item.code.lowercased().contains(q)
            return matchGroup && matchQuery
        }
    }

    private var activeCount: Int { enabledIds.count }
    private var totalCount: Int { ServerSecurityCatalog.all.count }
    private var activePct: Int { Int(round(Double(activeCount) / Double(max(1, totalCount)) * 100.0)) }

    var body: some View {
        VStack(spacing: 8) {
            VStack(spacing: 8) {
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.shield.fill")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(activeCount >= 100 ? Color(studioHex: "#40E894") : (activeCount >= 60 ? theme.accent : Color(studioHex: "#F8525E")))
                    VStack(alignment: .leading, spacing: 1) {
                        Text("KHO BẢO MẬT SERVER · \(activeCount)/\(totalCount) BẬT")
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundColor(theme.primaryText)
                            .lineLimit(1)
                        Text("Mức phòng thủ hiện tại: \(activePct)% · 8 phân hệ chuyên sâu")
                            .font(.system(size: 9.8))
                            .foregroundColor(theme.mutedText)
                            .lineLimit(1)
                    }
                    Spacer(minLength: 2)
                    Text("\(activePct)%")
                        .font(.system(size: 12, weight: .heavy, design: .monospaced))
                        .foregroundColor(theme.accentText)
                        .padding(.horizontal, 8).padding(.vertical, 4)
                        .background(activeCount >= 100 ? Color(studioHex: "#40E894") : theme.accent)
                        .clipShape(Capsule())
                }

                HStack(spacing: 6) {
                    presetBtn("Bật 120/120", tint: Color(studioHex: "#40E894")) {
                        enabledIds = Set(ServerSecurityCatalog.all.map(\.id))
                        persist()
                    }
                    presetBtn("Chuẩn Gợi Ý", tint: theme.accent) {
                        enabledIds = ServerSecurityCatalog.defaultEnabledIds
                        persist()
                    }
                    presetBtn("Under Attack", tint: Color(studioHex: "#F8525E")) {
                        var next = Set(ServerSecurityCatalog.all.map(\.id))
                        next.remove("aud_09")
                        enabledIds = next
                        persist()
                    }
                    presetBtn("Tắt Hết", tint: theme.mutedText) {
                        enabledIds = []
                        persist()
                    }
                }
            }
            .padding(10)
            .background(theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(theme.border, lineWidth: 0.9))

            HStack(spacing: 7) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(theme.mutedText)
                if isPreviewMode {
                    TextField("Tìm trong 120 công nghệ (DDoS, SQLi, HWID, VPN...)", text: $searchText)
                        .font(.system(size: 11.5))
                        .foregroundColor(theme.primaryText)
                        .autocorrectionDisabled(true)
                } else {
                    Text("Tìm trong 120 công nghệ (DDoS, SQLi, HWID, VPN...)")
                        .font(.system(size: 11.5))
                        .foregroundColor(theme.mutedText.opacity(0.8))
                        .lineLimit(1)
                    Spacer(minLength: 0)
                }
                if !searchText.isEmpty && isPreviewMode {
                    Button(action: { searchText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 13))
                            .foregroundColor(theme.mutedText)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 10)
            .frame(height: 34)
            .background(theme.sunken)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(theme.border, lineWidth: 0.85))

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(ServerSecGroup.allCases) { grp in
                        let on = selectedGroup == grp
                        let cnt = grp == .all
                            ? enabledIds.count
                            : ServerSecurityCatalog.all.filter { $0.group == grp && enabledIds.contains($0.id) }.count
                        let tot = grp == .all ? totalCount : 15
                        Button(action: {
                            guard isPreviewMode else { return }
                            StudioHaptics.selection()
                            selectedGroup = grp
                        }) {
                            HStack(spacing: 4) {
                                Image(systemName: grp.icon)
                                    .font(.system(size: 9.5, weight: .bold))
                                Text(grp == .all ? "Tất cả (\(cnt)/\(tot))" : "\(grp.title) \(cnt)/\(tot)")
                                    .font(.system(size: 10, weight: on ? .bold : .semibold))
                            }
                            .foregroundColor(on ? theme.accentText : theme.primaryText)
                            .padding(.horizontal, 10)
                            .frame(height: 28)
                            .background(on ? theme.accent : theme.card)
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(on ? theme.accent : theme.border, lineWidth: 0.85))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            ScrollView(.vertical, showsIndicators: false) {
                LazyVStack(spacing: 7) {
                    ForEach(isPreviewMode ? filteredControls : Array(filteredControls.prefix(8))) { item in
                        let isOn = enabledIds.contains(item.id)
                        HStack(spacing: 9) {
                            VStack(alignment: .leading, spacing: 2.5) {
                                HStack(spacing: 5) {
                                    Text(item.code)
                                        .font(.system(size: 8.6, weight: .heavy, design: .monospaced))
                                        .foregroundColor(isOn ? theme.accent : theme.mutedText)
                                        .padding(.horizontal, 5).padding(.vertical, 1.5)
                                        .background((isOn ? theme.accent : theme.mutedText).opacity(0.14))
                                        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                                    Text(item.title)
                                        .font(.system(size: 11.8, weight: .bold))
                                        .foregroundColor(theme.primaryText)
                                        .lineLimit(1)
                                    if item.level == "STRICT" {
                                        Text("PRO")
                                            .font(.system(size: 7.8, weight: .black, design: .monospaced))
                                            .foregroundColor(Color(studioHex: "#F8C040"))
                                            .padding(.horizontal, 4).padding(.vertical, 1)
                                            .background(Color(studioHex: "#F8C040").opacity(0.15))
                                            .clipShape(Capsule())
                                    }
                                }
                                Text(item.detail)
                                    .font(.system(size: 10))
                                    .foregroundColor(theme.mutedText)
                                    .lineLimit(2)
                            }
                            Spacer(minLength: 4)
                            Toggle("", isOn: Binding(
                                get: { enabledIds.contains(item.id) },
                                set: { newVal in
                                    guard isPreviewMode else { return }
                                    StudioHaptics.selection()
                                    if newVal { enabledIds.insert(item.id) }
                                    else { enabledIds.remove(item.id) }
                                    persist()
                                }
                            ))
                            .labelsHidden()
                            .tint(theme.accent)
                            .scaleEffect(0.84)
                            .frame(width: 44)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(theme.card)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(isOn ? theme.accent.opacity(0.38) : theme.border.opacity(0.85), lineWidth: 0.9)
                        )
                    }
                }
                .padding(.bottom, 12)
            }
        }
        .onAppear {
            if !loaded {
                load()
                loaded = true
            }
        }
    }

    private func presetBtn(_ title: String, tint: Color, action: @escaping () -> Void) -> some View {
        Button(action: {
            guard isPreviewMode else { return }
            StudioHaptics.medium()
            action()
        }) {
            Text(title)
                .font(.system(size: 9.2, weight: .bold))
                .foregroundColor(tint)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .frame(maxWidth: .infinity)
                .frame(height: 26)
                .background(tint.opacity(0.13))
                .clipShape(RoundedRectangle(cornerRadius: 7.5, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 7.5, style: .continuous).stroke(tint.opacity(0.45), lineWidth: 0.8))
        }
        .buttonStyle(.plain)
    }

    private func persist() {
        UserDefaults.standard.set(Array(enabledIds), forKey: persistKey)
    }

    private func load() {
        if let saved = UserDefaults.standard.stringArray(forKey: persistKey) {
            enabledIds = Set(saved)
        }
    }
}
