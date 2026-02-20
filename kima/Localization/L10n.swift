import Foundation

enum L10n {
    static func tr(_ key: String, _ fallback: String) -> String {
        NSLocalizedString(key, tableName: nil, bundle: .main, value: fallback, comment: "")
    }

    static func f(_ key: String, _ fallback: String, _ args: CVarArg...) -> String {
        let format = tr(key, fallback)
        return String(format: format, locale: Locale.current, arguments: args)
    }
}

extension TaijiMovement {
    var localizedName: String {
        L10n.tr("movement.\(pathAssetName).name", name)
    }

    var localizedBreathPattern: String {
        L10n.tr("movement.\(pathAssetName).breath", breathPattern)
    }

    func localizedStep(at index: Int) -> String {
        guard steps.indices.contains(index) else { return "" }
        return L10n.tr("movement.\(pathAssetName).step.\(index + 1)", steps[index])
    }
}
