import Foundation
import SwiftUI

struct AIConnectionSettings {
    static let enabledKey = "tocfl.ai.enabled.v1"
    static let baseURLKey = "tocfl.ai.baseURL.v1"
    static let modelKey = "tocfl.ai.model.v1"
    static let providerKey = "tocfl.ai.provider.v1"

    static var baseURL: URL? {
        let raw = UserDefaults.standard.string(forKey: baseURLKey) ?? ""
        guard let url = URL(string: raw), ["https", "http"].contains(url.scheme?.lowercased() ?? ""), url.host != nil else { return nil }
        return url
    }
}

struct AIHealthResponse: Decodable {
    let status: String
    let service: String?
}

final class AIAPIClient {
    enum ClientError: LocalizedError {
        case disabled, invalidURL, badResponse, server(String)
        var errorDescription: String? {
            switch self {
            case .disabled: return "AI đang tắt trong Cài đặt."
            case .invalidURL: return "Địa chỉ backend chưa hợp lệ. Hãy dùng URL HTTPS của API Gateway."
            case .badResponse: return "Backend trả về phản hồi không hợp lệ."
            case .server(let message): return message
            }
        }
    }

    struct ChatPayload: Encodable {
        let message: String
        let task: String
        let provider: String
        let model: String?
        let context: String?
    }

    struct ChatResult: Decodable {
        let provider: String
        let model: String
        let text: String
    }

    func send(message: String, task: String = "chat", context: String? = nil) async throws -> ChatResult {
        guard UserDefaults.standard.bool(forKey: AIConnectionSettings.enabledKey) else { throw ClientError.disabled }
        guard let base = AIConnectionSettings.baseURL else { throw ClientError.invalidURL }
        let url = base.appendingPathComponent("v1").appendingPathComponent("ai").appendingPathComponent("chat")
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 90
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let provider = UserDefaults.standard.string(forKey: AIConnectionSettings.providerKey) ?? "auto"
        let model = UserDefaults.standard.string(forKey: AIConnectionSettings.modelKey)
        request.httpBody = try JSONEncoder().encode(ChatPayload(message: message, task: task, provider: provider, model: model?.isEmpty == true ? nil : model, context: context))
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw ClientError.badResponse }
        guard (200..<300).contains(http.statusCode) else {
            let detail = (try? JSONSerialization.jsonObject(with: data) as? [String: Any])?["detail"] as? String
            throw ClientError.server(detail ?? "Backend trả mã HTTP \(http.statusCode).")
        }
        return try JSONDecoder().decode(ChatResult.self, from: data)
    }

    func checkHealth() async throws -> Bool {
        guard let base = AIConnectionSettings.baseURL else { throw ClientError.invalidURL }
        let url = base.appendingPathComponent("v1").appendingPathComponent("health")
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 12
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw ClientError.badResponse }
        guard (200..<300).contains(http.statusCode) else { throw ClientError.server("Backend trả mã HTTP \(http.statusCode).") }
        let health = try JSONDecoder().decode(AIHealthResponse.self, from: data)
        return health.status.lowercased() == "ok" || health.status.lowercased() == "healthy"
    }
}

struct AISettingsView: View {
    @AppStorage(AIConnectionSettings.enabledKey) private var enabled = false
    @AppStorage(AIConnectionSettings.baseURLKey) private var baseURL = ""
    @AppStorage(AIConnectionSettings.modelKey) private var model = ""
    @AppStorage(AIConnectionSettings.providerKey) private var provider = "auto"
    @State private var checking = false
    @State private var statusMessage = "Chưa kiểm tra kết nối"
    @State private var isHealthy: Bool?

    private let client = AIAPIClient()

    var body: some View {
        Form {
            Section {
                Toggle("Bật tính năng AI", isOn: $enabled)
                Picker("Nhà cung cấp", selection: $provider) {
                    Text("Tự động / Backend quyết định").tag("auto")
                    Text("Anthropic Claude").tag("anthropic")
                    Text("OpenAI").tag("openai")
                    Text("Tương thích OpenAI").tag("compatible")
                }
                TextField("Model (để trống nếu backend tự chọn)", text: $model)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            } footer: {
                Text("Ứng dụng không lưu API key của nhà cung cấp. Backend giữ khóa bí mật và thực hiện định tuyến model.")
            }
            Section("Backend API Gateway") {
                TextField("https://api.example.com", text: $baseURL)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                Button {
                    Task { await testConnection() }
                } label: {
                    HStack {
                        if checking { ProgressView() }
                        Text(checking ? "Đang kiểm tra…" : "Kiểm tra kết nối")
                    }
                }
                .disabled(checking || baseURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                HStack {
                    Image(systemName: isHealthy == true ? "checkmark.circle.fill" : (isHealthy == false ? "xmark.circle.fill" : "info.circle"))
                        .foregroundStyle(isHealthy == true ? .green : (isHealthy == false ? .red : .secondary))
                    Text(statusMessage).font(.footnote).foregroundStyle(.secondary)
                }
            }
            Section("Quyền riêng tư và Offline") {
                Label("30 bài học, sổ tay và lịch ôn vẫn hoạt động khi mất mạng.", systemImage: "wifi.slash")
                Label("Chỉ yêu cầu AI mới cần kết nối Internet.", systemImage: "lock.shield")
                Label("Không nhập API key trực tiếp vào ứng dụng.", systemImage: "key.slash")
            }
        }
        .navigationTitle("AI & API")
        .navigationBarTitleDisplayMode(.inline)
    }

    @MainActor
    private func testConnection() async {
        checking = true
        defer { checking = false }
        do {
            let healthy = try await client.checkHealth()
            isHealthy = healthy
            statusMessage = healthy ? "Kết nối backend thành công." : "Backend phản hồi nhưng trạng thái chưa sẵn sàng."
        } catch {
            isHealthy = false
            statusMessage = error.localizedDescription
        }
    }
}
