import Foundation
import SwiftData

// Вид вторсырья: фиксированный набор вариантов → enum
enum Material: String, CaseIterable, Identifiable, Codable {
    case plastic = "Пластик"
    case paper = "Бумага"
    case glass = "Стекло"
    case metal = "Металл"
    case batteries = "Батарейки"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .plastic: "waterbottle"
        case .paper: "newspaper"
        case .glass: "wineglass"
        case .metal: "cylinder"
        case .batteries: "battery.50"
        }
    }

    // эко-баллы за одну единицу (бутылку, кг, батарейку)
    var pointsPerUnit: Int {
        switch self {
        case .plastic: 2
        case .paper: 5
        case .glass: 3
        case .metal: 3
        case .batteries: 10
        }
    }
}

// Маркировка упаковки (справочник, только чтение) → struct
struct Marking: Identifiable, Hashable {
    let id = UUID()
    let code: Int              // цифра в треугольнике
    let short: String          // PET, HDPE, PAP…
    let title: String
    let examples: String
    let material: Material
    let recyclable: Bool
    let steps: [String]        // как подготовить

    static let samples: [Marking] = [
        Marking(code: 1, short: "PET", title: "Полиэтилентерефталат",
                examples: "Бутылки от воды и напитков, контейнеры от салатов",
                material: .plastic, recyclable: true,
                steps: ["Вылейте остатки", "Сомните бутылку", "Крышку сдайте отдельно"]),
        Marking(code: 2, short: "HDPE", title: "Полиэтилен высокой плотности",
                examples: "Флаконы от шампуня и бытовой химии, канистры",
                material: .plastic, recyclable: true,
                steps: ["Промойте от остатков", "Снимите дозатор", "Сплющите флакон"]),
        Marking(code: 5, short: "PP", title: "Полипропилен",
                examples: "Стаканчики от йогурта, крышки, контейнеры для еды",
                material: .plastic, recyclable: true,
                steps: ["Промойте", "Снимите фольгу с крышки", "Сложите стаканчики стопкой"]),
        Marking(code: 6, short: "PS", title: "Полистирол",
                examples: "Одноразовая посуда, подложки для мяса, пенопласт",
                material: .plastic, recyclable: false,
                steps: ["В Алматы почти не принимают", "Выбросьте в общий бак"]),
        Marking(code: 7, short: "OTHER", title: "Смешанный пластик",
                examples: "Пакеты от чипсов и кофе, многослойная упаковка",
                material: .plastic, recyclable: false,
                steps: ["Не перерабатывается", "Выбросьте в общий бак"]),
        Marking(code: 20, short: "PAP", title: "Гофрокартон",
                examples: "Коробки от доставки и техники",
                material: .paper, recyclable: true,
                steps: ["Снимите скотч", "Разберите и сложите коробку"]),
        Marking(code: 70, short: "GL", title: "Стекло бесцветное",
                examples: "Бутылки и банки",
                material: .glass, recyclable: true,
                steps: ["Ополосните", "Снимите крышку"])
    ]
}

// Пункт приёма (данные приходят из справочника приложения) → struct
struct RecyclePoint: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let address: String
    let materials: [Material]
    let hours: String
    var distanceKm: Double
    var isOpenNow: Bool

    static let samples: [RecyclePoint] = [
        RecyclePoint(name: "Фандомат Magnum Достык", address: "пр. Достык, 111",
                     materials: [.plastic, .metal], hours: "Ежедневно 08:00–23:00",
                     distanceKm: 0.6, isOpenNow: true),
        RecyclePoint(name: "Эко-пункт «Туран»", address: "ул. Сатпаева, 16а",
                     materials: [.plastic, .paper, .glass], hours: "Пн–Сб 09:00–19:00",
                     distanceKm: 1.2, isOpenNow: true),
        RecyclePoint(name: "Контейнеры ЖК «Нурлы Тау»", address: "пр. Аль-Фараби, 17",
                     materials: [.plastic, .glass], hours: "Круглосуточно",
                     distanceKm: 3.4, isOpenNow: true),
        RecyclePoint(name: "Kagaz Recycling", address: "ул. Рыскулова, 57",
                     materials: [.paper], hours: "Пн–Пт 09:00–18:00",
                     distanceKm: 6.8, isOpenNow: false),
        RecyclePoint(name: "Приём батареек в Технодоме", address: "ТРЦ Mega, Розыбакиева, 247а",
                     materials: [.batteries], hours: "Ежедневно 10:00–22:00",
                     distanceKm: 4.1, isOpenNow: true)
    ]
}

extension RecyclePoint {
    var distanceText: String {
        distanceKm < 1 ? "\(Int(distanceKm * 1000)) м" : String(format: "%.1f км", distanceKm)
    }
    var materialsText: String {
        materials.map(\.rawValue).joined(separator: " · ")
    }
}

// Запись «Я сдал» — создаёт пользователь, хранится между запусками → @Model class
@Model
final class Delivery {
    var materialRaw: String
    var count: Int
    var pointName: String
    var date: Date

    init(material: Material, count: Int, pointName: String, date: Date = .now) {
        self.materialRaw = material.rawValue
        self.count = count
        self.pointName = pointName
        self.date = date
    }

    var material: Material { Material(rawValue: materialRaw) ?? .plastic }
    var points: Int { count * material.pointsPerUnit }
}
