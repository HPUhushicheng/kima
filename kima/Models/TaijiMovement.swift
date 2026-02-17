import Foundation

struct TaijiMovement: Identifiable, Codable, Hashable {
    let id: UUID
    let name: String
    let level: Int
    let duration: Int
    let steps: [String]
    let breathPattern: String
    let pathAssetName: String
}

extension TaijiMovement {
    static let sample: [TaijiMovement] = [
        TaijiMovement(
            id: UUID(),
            name: "起势",
            level: 1,
            duration: 20,
            steps: ["双脚与肩同宽", "沉肩坠肘", "缓慢抬手后下按"],
            breathPattern: "吸-呼",
            pathAssetName: "rise_start"
        ),
        TaijiMovement(
            id: UUID(),
            name: "野马分鬃",
            level: 1,
            duration: 25,
            steps: ["重心转移", "一手前棚", "另一手按向胯侧"],
            breathPattern: "吸-呼-呼",
            pathAssetName: "wild_horse"
        ),
        TaijiMovement(
            id: UUID(),
            name: "白鹤亮翅",
            level: 1,
            duration: 24,
            steps: ["右手上提", "左手下按", "胸背舒展定式"],
            breathPattern: "吸-停-呼",
            pathAssetName: "white_crane"
        ),
        TaijiMovement(
            id: UUID(),
            name: "搂膝拗步",
            level: 2,
            duration: 28,
            steps: ["转腰带手", "前弓步推掌", "后脚稳固支撑"],
            breathPattern: "吸-呼",
            pathAssetName: "brush_knee"
        ),
        TaijiMovement(
            id: UUID(),
            name: "手挥琵琶",
            level: 2,
            duration: 24,
            steps: ["后坐虚步", "双手合抱", "前后开合有序"],
            breathPattern: "吸-呼-吸",
            pathAssetName: "lute_hand"
        ),
        TaijiMovement(
            id: UUID(),
            name: "倒卷肱",
            level: 2,
            duration: 30,
            steps: ["退步沉肘", "引手后撤", "前手平推"],
            breathPattern: "呼-吸-呼",
            pathAssetName: "repulse_monkey"
        ),
        TaijiMovement(
            id: UUID(),
            name: "揽雀尾",
            level: 3,
            duration: 32,
            steps: ["棚、捋、挤、按", "重心左右转换", "动作连贯圆活"],
            breathPattern: "吸-呼-呼-呼",
            pathAssetName: "grasp_bird_tail"
        ),
        TaijiMovement(
            id: UUID(),
            name: "十字手",
            level: 1,
            duration: 18,
            steps: ["双手交叉", "缓慢收势", "呼吸归于平稳"],
            breathPattern: "吸-呼",
            pathAssetName: "cross_hands"
        )
    ]
}
