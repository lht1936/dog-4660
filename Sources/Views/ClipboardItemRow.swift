import SwiftUI

struct ClipboardItemRow: View {
    let item: ClipboardItem
    let isSelected: Bool
    let clipboardManager: ClipboardManager
    let onTap: () -> Void
    
    @State private var isHovered = false
    
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            VStack(alignment: .leading, spacing: 4) {
                Text(item.displayText)
                    .font(.system(size: 13))
                    .lineLimit(2)
                    .foregroundColor(.primary)
                
                HStack(spacing: 8) {
                    Text(item.timeAgo)
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                    
                    if item.isPinned {
                        Image(systemName: "pin.fill")
                            .font(.system(size: 10))
                            .foregroundColor(.orange)
                    }
                    
                    if item.isFavorite {
                        Image(systemName: "star.fill")
                            .font(.system(size: 10))
                            .foregroundColor(.yellow)
                    }
                }
            }
            
            Spacer()
            
            if isHovered {
                HStack(spacing: 4) {
                    Button(action: {
                        clipboardManager.togglePin(item: item)
                    }) {
                        Image(systemName: item.isPinned ? "pin.fill" : "pin")
                            .font(.system(size: 12))
                            .foregroundColor(item.isPinned ? .orange : .secondary)
                    }
                    .buttonStyle(.borderless)
                    .help(item.isPinned ? "取消置顶" : "置顶")
                    
                    Button(action: {
                        clipboardManager.toggleFavorite(item: item)
                    }) {
                        Image(systemName: item.isFavorite ? "star.fill" : "star")
                            .font(.system(size: 12))
                            .foregroundColor(item.isFavorite ? .yellow : .secondary)
                    }
                    .buttonStyle(.borderless)
                    .help(item.isFavorite ? "取消收藏" : "收藏")
                    
                    Button(action: {
                        clipboardManager.deleteItem(item: item)
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                    .buttonStyle(.borderless)
                    .help("删除")
                }
                .padding(.trailing, 4)
            }
        }
        .padding(10)
        .contentShape(Rectangle())
        .onTapGesture {
            onTap()
        }
        .onHover { hovering in
            isHovered = hovering
        }
        .background(
            RoundedRectangle(cornerRadius: 4)
                .fill(isSelected ? Color.accentColor.opacity(0.1) : Color.clear)
        )
    }
}
