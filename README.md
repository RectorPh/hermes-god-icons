# hermes-god-icons

70 icon thần Hy Lạp cho [Hermes Agent](https://github.com/NousResearch/hermes-agent), dùng làm avatar agent trong theme **Aether** và làm icon shortcut trên Windows.

![70 icon](preview.jpg)

Repo có ba phần:

| Phần | Tác dụng |
|---|---|
| Plugin `agent-avatar` | Trang chọn avatar cho sidebar của theme Aether: bấm một trong 70 icon, hoặc chọn ảnh riêng. Avatar đổi ngay, không cần khởi động lại. Mọi icon nằm sẵn trong `plugin.js`, nên trang chạy được khi không có mạng. |
| `ico/` | 70 file `.ico` (16–256 px) để gắn cho shortcut trên Windows. |
| `install.ps1` | Cài theme Aether (từ [melinenguyen/hermes-aether-meline-customized](https://github.com/melinenguyen/hermes-aether-meline-customized)), plugin `agent-avatar` và shortcut **Hermes** ngoài Desktop có icon bạn chọn. |

## Vì sao trên Windows không đổi được icon taskbar

Hermes cho Windows được cài dưới dạng gói MSIX. Icon trên taskbar và Start menu nằm trong gói đó, mà gói có chữ ký số, nên muốn đổi thì phải đóng gói và ký lại app. Shortcut ngoài Desktop là chỗ duy nhất gắn được icon riêng: shortcut hiện icon bạn chọn, còn khi Hermes đang chạy thì taskbar vẫn hiện icon Hermes gốc.

Trên macOS thì đổi được cả icon trong Dock, nhưng việc đó cần thêm một job nền riêng. Repo này không có job đó.

## Cài nhanh: nhờ agent

Gửi câu này cho Hermes:

> Cài icon từ https://github.com/RectorPh/hermes-god-icons theo mục "Cho agent" trong README.

## Cài tay trên Windows

Mở **PowerShell** (không cần quyền Admin) và dán:

```powershell
irm https://raw.githubusercontent.com/RectorPh/hermes-god-icons/main/install.ps1 | iex
```

Lệnh này dùng icon `apollo-sun-mono` cho shortcut. Muốn chọn icon khác, ví dụ `zeus-storm`:

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/RectorPh/hermes-god-icons/main/install.ps1))) -Icon zeus-storm
```

Tên icon nằm dưới mỗi ô trong ảnh ở đầu trang, hoặc trong [`icons.txt`](icons.txt). Tùy chọn khác: `-NoAether` (đã có Aether hoặc không muốn cài), `-NoShortcut`, `-List`, `-Uninstall`.

Sau khi cài:

1. Thoát hẳn Hermes rồi mở lại. Theme Aether tự bật. Nếu không, vào Settings → Appearance và chọn **Aether**.
2. Bấm **Ctrl+K** → **Agent avatar**, rồi bấm một icon. Avatar trên sidebar đổi ngay.
3. Mở Hermes bằng shortcut **Hermes** mới ngoài Desktop.

Theme Aether đổi chữ "Hermes" thành "Aether" ở nhiều chỗ trong giao diện. Muốn quay lại theme cũ thì vào Settings → Appearance chọn theme khác, hoặc tắt plugin Aether trong Settings → Plugins. Tác giả Aether mới thử theme này trên macOS.

## Cài trên macOS

Plugin `agent-avatar` chạy được trên macOS. Chép thư mục `desktop-plugins/agent-avatar` vào `~/.hermes/desktop-plugins/`. Cài Aether theo README của repo Aether.

## Cho agent

Làm đúng các bước sau. Không sửa `config.yaml` bằng tay.

**Windows** (PowerShell):

1. Kiểm tra Hermes đã cài: `Test-Path "$env:LOCALAPPDATA\hermes"` (hoặc `$env:HERMES_HOME` nếu biến này có giá trị). Nếu kết quả là `False`, dừng lại và báo cho người dùng.
2. Hỏi người dùng trong một lần hỏi: (a) dùng icon nào cho shortcut (gửi link ảnh `preview.jpg` của repo; mặc định `apollo-sun-mono`), (b) đã cài theme Aether chưa. Nếu không hỏi được, dùng mặc định và cài Aether.
3. Chạy: `& ([scriptblock]::Create((irm https://raw.githubusercontent.com/RectorPh/hermes-god-icons/main/install.ps1))) -Icon <tên>`. Thêm `-NoAether` nếu người dùng đã có Aether.
4. Kiểm tra: `Get-ChildItem "$env:LOCALAPPDATA\hermes\desktop-plugins"` phải có `agent-avatar` (và `athena-theme` nếu cài Aether); `Test-Path "$([Environment]::GetFolderPath('Desktop'))\Hermes.lnk"` phải là `True`.
5. Báo người dùng ba bước "Sau khi cài". Agent không tự chọn avatar được: người dùng bấm Ctrl+K → Agent avatar.

**macOS**: chép `desktop-plugins/agent-avatar` vào `~/.hermes/desktop-plugins/`, rồi báo người dùng mở ⌘K → Agent avatar. Không đụng tới icon của Hermes.app.

## Gỡ cài đặt

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/RectorPh/hermes-god-icons/main/install.ps1))) -Uninstall
```

Lệnh này gỡ `agent-avatar`, Aether, shortcut và thư mục icon. Bản sao lưu nằm trong `%LOCALAPPDATA%\hermes\backups\`.

## Dựng lại từ thư mục icon

`python3 build.py "<thư mục icon>"` đọc `<Tên>/icon.png` và `<Tên>/icon-<x>.png`, rồi tạo lại `plugin.js`, `ico/`, `icons.txt` và `preview.jpg`. Cần Pillow có hỗ trợ WebP. Sửa giao diện plugin trong `src/agent-avatar.template.js`, không sửa `plugin.js`.

## Bản quyền

Code (`build.py`, `install.ps1`, template plugin) dùng giấy phép MIT. Ảnh icon thì không: xem [NOTICE.md](NOTICE.md).
