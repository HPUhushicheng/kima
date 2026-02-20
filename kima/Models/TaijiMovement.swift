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
            steps: ["并步直立", "侧开左步", "双臂平举", "屈膝按掌"],
            breathPattern: "吸-呼",
            pathAssetName: "起势"
        ),
        TaijiMovement(
            id: UUID(),
            name: "野马分鬃",
            level: 1,
            duration: 25,
            steps: ["丁步抱球", "迈步成弓步", "上下斜向分掌", "沉肩松胯收势"],
            breathPattern: "吸-呼-呼",
            pathAssetName: "野马分鬃"
        ),
        TaijiMovement(
            id: UUID(),
            name: "搂膝拗步",
            level: 2,
            duration: 28,
            steps: ["丁步抱球", "迈步成弓步", "对侧推掌", "搂膝合步"],
            breathPattern: "吸-呼",
            pathAssetName: "搂膝拗步"
        ),
        TaijiMovement(
            id: UUID(),
            name: "倒卷肱",
            level: 2,
            duration: 30,
            steps: ["沉胯稳身", "后手展平翻掌", "重心后移", "前手平推"],
            breathPattern: "呼-吸-呼",
            pathAssetName: "太极拳倒卷肱"
        ),
        TaijiMovement(
            id: UUID(),
            name: "云手",
            level: 2,
            duration: 26,
            steps: ["重心侧移", "单手划弧过面", "横向收步", "双手立圆交替"],
            breathPattern: "吸-呼-吸",
            pathAssetName: "太极云手"
        ),
        TaijiMovement(
            id: UUID(),
            name: "金鸡独立",
            level: 3,
            duration: 24,
            steps: ["重心沉于单腿", "对侧提膝", "屈肘上挑", "稳住中轴"],
            breathPattern: "吸-停-呼",
            pathAssetName: "金鸡独立"
        ),
        TaijiMovement(
            id: UUID(),
            name: "蹬脚",
            level: 2,
            duration: 22,
            steps: ["双手交抱", "展臂稳定", "提膝蓄力", "脚跟发力蹬出"],
            breathPattern: "吸-呼",
            pathAssetName: "蹬脚"
        ),
        TaijiMovement(
            id: UUID(),
            name: "揽雀尾",
            level: 3,
            duration: 32,
            steps: ["迈步掤臂", "翻掌后捋", "搭腕前挤", "后坐分开", "双按前推"],
            breathPattern: "吸-呼-呼-呼",
            pathAssetName: "揽雀尾"
        )
    ]
}
