import SwiftUI

struct PointsListView: View {
    var preselected: Material?
    @State private var filter: Material?

    init(preselected: Material? = nil) {
        self.preselected = preselected
    }

    var points: [RecyclePoint] {
        RecyclePoint.samples
            .filter { p in filter.map { p.materials.contains($0) } ?? true }
            .sorted { $0.distanceKm < $1.distanceKm }
    }

    var body: some View {
        List {
            Picker("Материал", selection: $filter) {
                Text("Все").tag(Material?.none)
                ForEach(Material.allCases) { m in
                    Text(m.rawValue).tag(Material?.some(m))
                }
            }
            .pickerStyle(.menu)

            ForEach(points) { point in
                NavigationLink {
                    PointDetailView(point: point)
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(point.name).font(.headline)
                            Spacer()
                            Text(point.distanceText).foregroundStyle(.secondary)
                        }
                        Text(point.materialsText).font(.subheadline)
                        Text(point.isOpenNow ? "Открыто сейчас" : "Закрыто")
                            .font(.caption.bold())
                            .foregroundStyle(point.isOpenNow ? .green : .secondary)
                    }
                }
            }
        }
        .navigationTitle("Пункты рядом")
        .onAppear { if filter == nil { filter = preselected } }
    }
}

struct PointDetailView: View {
    let point: RecyclePoint
    @State private var showAdd = false

    var body: some View {
        List {
            Section {
                LabeledContent("Адрес", value: point.address)
                LabeledContent("Часы", value: point.hours)
                LabeledContent("Расстояние", value: point.distanceText)
            }
            Section("Принимает") {
                ForEach(point.materials) { m in
                    Label(m.rawValue, systemImage: m.symbol)
                }
            }
            Section {
                Button("Я сдал здесь") { showAdd = true }
                    .frame(minHeight: 44)
            }
        }
        .navigationTitle(point.name)
        .sheet(isPresented: $showAdd) {
            AddDeliveryView(pointName: point.name, material: point.materials.first ?? .plastic)
        }
    }
}

#Preview {
    NavigationStack { PointsListView() }
        .modelContainer(for: Delivery.self, inMemory: true)
}
