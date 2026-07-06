import HarborCore
import SwiftUI

struct BrowserView: View {
    @State private var viewModel = BrowserViewModel()

    var body: some View {
        NavigationSplitView {
            SidebarView(viewModel: viewModel)
                .navigationSplitViewColumnWidth(min: 180, ideal: 220)
        } detail: {
            VStack(spacing: 0) {
                PathBarView(viewModel: viewModel)
                Divider()
                FileListView(viewModel: viewModel)
            }
            .navigationTitle(viewModel.title)
            .toolbar {
                ToolbarItemGroup(placement: .navigation) {
                    Button {
                        viewModel.goBack()
                    } label: {
                        Label("Back", systemImage: "chevron.left")
                    }
                    .disabled(!viewModel.canGoBack)

                    Button {
                        viewModel.goForward()
                    } label: {
                        Label("Forward", systemImage: "chevron.right")
                    }
                    .disabled(!viewModel.canGoForward)
                }

                ToolbarItemGroup {
                    Button {
                        viewModel.goUp()
                    } label: {
                        Label("Parent Folder", systemImage: "arrow.up")
                    }

                    Button {
                        viewModel.refresh()
                    } label: {
                        Label("Refresh", systemImage: "arrow.clockwise")
                    }

                    Button {
                        viewModel.createFolder()
                    } label: {
                        Label("New Folder", systemImage: "folder.badge.plus")
                    }

                    Button {
                        viewModel.renameSelectedItem()
                    } label: {
                        Label("Rename", systemImage: "pencil")
                    }
                    .disabled(viewModel.selectedItem == nil)

                    Button {
                        viewModel.deleteSelectedItem()
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                    .disabled(viewModel.selectedItem == nil)
                }

                ToolbarItemGroup {
                    Button {
                        viewModel.uploadFilesToCurrentRemoteFolder()
                    } label: {
                        Label("Upload", systemImage: "square.and.arrow.up")
                    }
                    .disabled(!viewModel.isRemote)

                    Button {
                        viewModel.downloadSelectedItem()
                    } label: {
                        Label("Download", systemImage: "square.and.arrow.down")
                    }
                    .disabled(!viewModel.canDownloadSelection)
                }
            }
        }
        .task {
            await viewModel.load()
        }
        .sheet(isPresented: $viewModel.showingAddSFTPServer) {
            AddSFTPServerView(viewModel: viewModel)
        }
    }
}
