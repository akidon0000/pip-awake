/// 設定で選べる大きさのひな形。小窓が小さい順に並べる。
/// PiP 窓の実際の寸法は iOS が決める。横幅があまり変わらないので、横長なほど細く小さくなる
enum SizeTemplate: CaseIterable, Identifiable {
    case bar
    case small
    case medium
    case large
    case square

    var id: Self { self }

    var style: ClockFrameStyle {
        switch self {
        case .bar: ClockFrameStyle(width: 640, height: 40)
        case .small: ClockFrameStyle(width: 480, height: 60)
        case .medium: ClockFrameStyle(width: 400, height: 100)
        case .large: ClockFrameStyle(width: 300, height: 150)
        case .square: ClockFrameStyle(width: 150, height: 150)
        }
    }

    var title: String {
        switch self {
        case .bar: "上のバー（最小）"
        case .small: "小さめ"
        case .medium: "標準"
        case .large: "大きめ"
        case .square: "正方形（最大）"
        }
    }

    var detail: String {
        switch self {
        case .bar: "いちばん細い。画面の上に寄せて使う"
        case .small: "バーより少し太く、時間が見やすい"
        case .medium: "時間が読みやすい横長"
        case .large: "離れていても時間が読める"
        case .square: "いちばん場所を取る"
        }
    }
}
