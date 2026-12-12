import SwiftUI
import SwiftData

// Сценарий 2: «Мой вклад» → «Добавить сдачу» → запись в списке
struct ImpactView: View {
    @Query(sort: \Delivery.date, order: .reverse) private var deliveries: [Delivery]
    @Environment(\.modelContext) private var context
    @State private var showAdd = false

    var totalPoints: Int { deliveries.reduce(0) { $0 + $1.points } }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading) {
                        Text("\(totalPoints)").font(.system(size: 44, weight: .bold))
                        Text("эко-баллов").foregroundStyle(.secondary)
                    }
                    .accessibilityElement(children: .combine)
                }
                Section("История") {
                    if deliveries.isEmpty {
                        Text("Пока пусто. Сдайте вторсырьё и нажмите «+».")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(deliveries) { d in
                        HStack {
                            Image(systemName: d.material.symbol)
                            VStack(alignment: .leading) {
                                Text("\(d.material.rawValue) · \(d.count) шт.").font(.headline)
                                Text("\(d.pointName) · \(d.date.formatted(date: .abbreviated, time: .omitted))")
                                    .font(.subheadline).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text("+\(d.points)").bold().foregroundStyle(.green)
                        }
                    }
                    .onDelete { offsets in
                        for i in offsets { context.delete(deliveries[i]) }
                    }
                }
            }
            .navigationTitle("Мой вклад")
            .toolbar {
                Button { showAdd = true } label: { Image(systemName: "plus") }
                    .accessibilityLabel("Добавить сдачу")
            }
            .sheet(isPresented: $showAdd) { AddDeliveryView() }
        }
    }
}

struct AddDeliveryView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    @State private var pointName: String
    @State private var material: Material
    @State private var count = 1
    @State private var date = Date.now

    init(pointName: String = "", material: Material = .plastic) {
        _pointName = State(initialValue: pointName)
        _material = State(initialValue: material)
    }

    var body: some View {
        NavigationStack {
            Form {
                Picker("Что сдали", selection: $material) {
                    ForEach(Material.allCases) { Text($0.rawValue).tag($0) }
                }
                Stepper("Количество: \(count)", value: $count, in: 1...200)
                TextField("Пункт приёма", text: $pointName)
                DatePicker("Когда", selection: $date, displayedComponents: .date)
                Text("Начислим \(count * material.pointsPerUnit) эко-баллов")
                    .foregroundStyle(.secondary)
            }
            .navigationTitle("Добавить сдачу")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить") {
                        let d = Delivery(material: material, count: count,
                                         pointName: pointName.trimmingCharacters(in: .whitespaces), date: date)
                        context.insert(d)
                        dismiss()
                    }
                    .disabled(pointName.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}

#Preview {
    ImpactView()
        .modelContainer(for: Delivery.self, inMemory: true)
}
