import HarborCore
import SwiftUI

struct FileListView: View {
    @Bindable var viewModel: BrowserViewModel

    var body: some View {
        ZStack {
            Table(viewModel.items, selection: $viewModel.selection) {
                TableColumn("Name") { item in
                    HStack(spacing: 8) {
                        Image(systemName: item.kind.systemImage)
                            .foregroundStyle(item.kind == .directory ? .blue : .secondary)
                            .frame(width: 18)
                        Text(item.name)
                            .lineLimit(1)
                    }
                    .contentShape(Rectangle())
                    .onTapGesture(count: 2) {
                        viewModel.open(item)
                    }
                }

                TableColumn("Size") { item in
                    Text(item.displaySize)
                        .foregroundStyle(.secondary)
                }
                .width(min: 90, ideal: 120)

                TableColumn("Modified") { item in
                    Text(item.displayModifiedDate)
                        .foregroundStyle(.secondary)
                }
                .width(min: 150, ideal: 190)
            }

            if viewModel.loadState == .loading {
                ProgressView()
                    .controlSize(.large)
            }

            if case .failed(let message) = viewModel.loadState {
                ContentUnavailableView(
                    "Cannot Open Folder",
                    systemImage: "exclamationmark.triangle",
                    description: Text(message)
                )
            }

            if viewModel.loadState == .loaded, viewModel.items.isEmpty {
                ContentUnavailableView(
                    "Empty Folder",
                    systemImage: "folder",
                    description: Text("There are no files in this folder.")
                )
            }
        }
    }
}

private extension FileItem.Kind {
    var systemImage: String {
        switch self {
        case .directory:
            return "folder"
        case .symbolicLink:
            return "arrow.up.forward.app"
        case .file:
            return "doc"
        case .other:
            return "questionmark.square"
        }
    }
}

private extension FileItem {
    var displaySize: String {
        guard kind != .directory, let byteSize else {
            return "--"
        }

        return ByteCountFormatter.string(fromByteCount: byteSize, countStyle: .file)
    }

    var displayModifiedDate: String {
        guard let modifiedAt else {
            return "--"
        }

        return modifiedAt.formatted(date: .abbreviated, time: .shortened)
    }
}

