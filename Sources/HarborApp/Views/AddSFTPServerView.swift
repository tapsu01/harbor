import HarborCore
import SwiftUI

struct AddSFTPServerView: View {
    let viewModel: BrowserViewModel

    @Environment(\.dismiss) private var dismiss
    @State private var displayName = ""
    @State private var host = ""
    @State private var port = "22"
    @State private var username = NSUserName()
    @State private var password = ""
    @State private var startPath = "."
    @State private var identityFilePath = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Add SFTP Server")
                .font(.title2.weight(.semibold))

            Form {
                TextField("Name", text: $displayName)
                TextField("Host", text: $host)
                TextField("Port", text: $port)
                TextField("Username", text: $username)
                SecureField("Password", text: $password)
                TextField("Start folder", text: $startPath)
                TextField("Identity file path", text: $identityFilePath)
            }
            .formStyle(.grouped)

            Text("Password is used for this session and is not saved yet. Identity file path is optional.")
                .font(.footnote)
                .foregroundStyle(.secondary)

            HStack {
                Spacer()

                Button("Cancel") {
                    dismiss()
                }
                .keyboardShortcut(.cancelAction)

                Button("Connect") {
                    connect()
                }
                .keyboardShortcut(.defaultAction)
                .disabled(!canConnect)
            }
        }
        .padding(20)
        .frame(width: 460)
    }

    private var canConnect: Bool {
        !host.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
            !username.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
            Int(port) != nil
    }

    private func connect() {
        let trimmedHost = host.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedUser = username.trimmingCharacters(in: .whitespacesAndNewlines)
        let profile = SFTPConnectionProfile(
            displayName: displayName.isEmpty ? trimmedHost : displayName,
            host: trimmedHost,
            port: Int(port) ?? 22,
            username: trimmedUser,
            startPath: startPath.trimmingCharacters(in: .whitespacesAndNewlines),
            identityFilePath: identityFilePath.trimmingCharacters(in: .whitespacesAndNewlines),
            password: password
        )

        viewModel.addSFTPProfile(profile)
        dismiss()
    }
}
