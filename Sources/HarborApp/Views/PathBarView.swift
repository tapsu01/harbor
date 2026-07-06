import HarborCore
import SwiftUI

struct PathBarView: View {
    @Bindable var viewModel: BrowserViewModel

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(components, id: \.path) { component in
                    Button {
                        viewModel.navigate(to: component.path)
                    } label: {
                        Text(component.title)
                            .lineLimit(1)
                    }
                    .buttonStyle(.borderless)

                    if component.path != components.last?.path {
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
        }
        .background(.bar)
    }

    private var components: [(title: String, path: FilePath)] {
        let url = URL(fileURLWithPath: viewModel.currentPath.rawValue)
        let parts = url.pathComponents
        var result: [(String, FilePath)] = []
        var current = ""

        for part in parts {
            if part == "/" {
                current = "/"
                result.append(("Macintosh HD", FilePath(current)))
            } else {
                current = URL(fileURLWithPath: current).appendingPathComponent(part).path
                result.append((part, FilePath(current)))
            }
        }

        return result
    }
}
