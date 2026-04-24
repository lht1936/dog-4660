import SwiftUI

struct ClipboardHistoryView: View {
    @ObservedObject var clipboardManager: ClipboardManager
    @State private var selectedItemId: UUID?
    @State private var showConfirmClear = false
    
    var body: some View {
        VStack(spacing: 0) {
            headerView
            
            Divider()
            
            searchBar
            
            Divider()
            
            if clipboardManager.filteredItems.isEmpty {
                emptyStateView
            } else {
                listView
            }
        }
        .frame(width: 400, height: 500)
        .alert("确认清空", isPresented: $showConfirmClear) {
            Button("取消", role: .cancel) { }
            Button("清空", role: .destructive) {
                clipboardManager.clearAll()
            }
        } message: {
            Text("确定要清空所有剪贴板记录吗？置顶的记录将被保留。")
        }
    }
    
    private var headerView: some View {
        HStack {
            Text("剪贴板历史")
                .font(.headline)
                .fontWeight(.semibold)
            
            Spacer()
            
            Text("\(clipboardManager.items.count) 条记录")
                .font(.caption)
                .foregroundColor(.secondary)
            
            Button(action: {
                showConfirmClear = true
            }) {
                Image(systemName: "trash")
                    .foregroundColor(.secondary)
            }
            .buttonStyle(.borderless)
            .help("清空所有记录")
        }
        .padding()
    }
    
    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            
            TextField("搜索记录...", text: $clipboardManager.searchText)
                .textFieldStyle(.plain)
                .font(.system(size: 13))
            
            if !clipboardManager.searchText.isEmpty {
                Button(action: {
                    clipboardManager.searchText = ""
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.borderless)
            }
        }
        .padding(8)
        .background(Color(nsColor: .controlBackgroundColor))
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 12) {
            Image(systemName: "clipboard")
                .font(.system(size: 40))
                .foregroundColor(.secondary)
            
            Text(clipboardManager.searchText.isEmpty ? "暂无剪贴板记录" : "未找到匹配的记录")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var listView: some View {
        List(clipboardManager.filteredItems) { item in
            ClipboardItemRow(
                item: item,
                isSelected: selectedItemId == item.id,
                clipboardManager: clipboardManager,
                onTap: {
                    clipboardManager.copyToClipboard(item: item)
                    selectedItemId = item.id
                }
            )
            .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0))
            .listRowSeparator(.visible)
        }
        .listStyle(.plain)
    }
}
