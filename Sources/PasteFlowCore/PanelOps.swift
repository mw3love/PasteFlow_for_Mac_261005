import Foundation

/// 패널에서 항목을 골라 큐를 지정할 때(C)의 순서 — 윈도우판 `_on_queue_select`와 같다.
public enum QueueSelection {
    /// - history: 최신 먼저(패널에 보이는 순서). 고른 항목부터 최신 쪽으로 → [고른 것, …, 최신].
    /// - pinned: 고정 순서. 고른 항목부터 첫 고정 쪽으로 거꾸로 → [고른 것, …, 첫 고정].
    /// 목록에 없으면 nil.
    public static func ids(for id: Int64, history: [Int64], pinned: [Int64]) -> [Int64]? {
        if let i = history.firstIndex(of: id) { return Array(history[0...i].reversed()) }
        if let i = pinned.firstIndex(of: id) { return Array(pinned[0...i].reversed()) }
        return nil
    }
}

/// 패널 여러 개 선택 — 클릭 = 하나만, ⌘클릭 = 넣기/빼기, ⇧클릭 = 기준점부터 범위.
/// `ids`는 고른 순서 그대로(⌘로 여러 개 고른 뒤 C = 이 순서로 큐), 맨 뒤가 키보드 기준 항목.
public struct PanelSelection: Equatable {
    public private(set) var ids: [Int64] = []
    /// ⇧클릭 범위의 시작점 — 마지막으로 그냥 클릭하거나 ⌘클릭한 항목.
    public private(set) var anchor: Int64?

    public init() {}

    public var focused: Int64? { ids.last }

    public mutating func select(_ id: Int64?) {
        ids = id.map { [$0] } ?? []
        anchor = id
    }

    public mutating func toggle(_ id: Int64) {
        if let i = ids.firstIndex(of: id) { ids.remove(at: i) } else { ids.append(id) }
        anchor = id
    }

    /// 기준점부터 `id`까지 화면 순서(`order`)로 — 누른 방향 그대로(아래→위로 누르면 아래 것부터).
    public mutating func extend(to id: Int64, in order: [Int64]) {
        guard let a = anchor, let i = order.firstIndex(of: a), let j = order.firstIndex(of: id) else {
            select(id)
            return
        }
        ids = i <= j ? Array(order[i...j]) : Array(order[j...i].reversed())
    }

    /// 목록을 다시 그린 뒤 사라진 항목을 뺀다.
    public mutating func keep(only existing: Set<Int64>) {
        ids.removeAll { !existing.contains($0) }
        if let a = anchor, !existing.contains(a) { anchor = ids.last }
    }
}

/// 고정 항목을 끌어 순서를 바꿀 때의 새 순서.
public enum PinOrder {
    /// `id`를 `target` 바로 앞으로 옮긴다(`target`이 nil이면 맨 뒤). 목록에 없던 id는 그 자리에 끼운다.
    public static func moving(_ id: Int64, before target: Int64?, in order: [Int64]) -> [Int64] {
        guard id != target else { return order }
        var result = order.filter { $0 != id }
        if let target, let i = result.firstIndex(of: target) { result.insert(id, at: i) } else { result.append(id) }
        return result
    }
}
