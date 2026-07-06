import SwiftUI

struct SidebarView: View {
    let viewModel: BrowserViewModel

    var body: some View {
        List {
            Section("Locations") {
                ForEach(viewModel.sidebarLocations) { location in
                    Button {
                        viewModel.navigate(to: location.location)
                    } label: {
                        Label(location.title, systemImage: location.systemImage)
                    }
                    .buttonStyle(.plain)
                }
            }

            Section("Remote") {
                ForEach(viewModel.sftpProfiles) { profile in
                    Button {
                        viewModel.openSFTPProfile(profile)
                    } label: {
                        Label(profile.displayName, systemImage: "server.rack")
                    }
                    .buttonStyle(.plain)
                }

                Button {
                    viewModel.showingAddSFTPServer = true
                } label: {
                    Label("Add SFTP Server", systemImage: "plus")
                }
                .buttonStyle(.plain)
            }
        }
    }
}
