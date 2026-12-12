import SwiftUI

// Сценарий 1: справочник маркировок → результат
struct CheckView: View {
    @State private var searchText = ""

    var filtered: [Marking] {
        if searchText.isEmpty { return Marking.samples }
        return Marking.samples.filter {
            String($0.code) == searchText ||
            $0.short.localizedCaseInsensitiveContains(searchText) ||
            $0.examples.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Label("Наведите камеру на значок ♻︎ — скоро", systemImage: "camera.viewfinder")
                        .foregroundStyle(.secondary)
                }
                Section("Маркировки") {
                    ForEach(filtered) { marking in
                        NavigationLink(value: marking) {
                            MarkingRow(marking: marking)
                        }
                    }
                }
            }
            .navigationTitle("Проверить упаковку")
            .searchable(text: $searchText, prompt: "Цифра из треугольника или «бутылка»")
            .navigationDestination(for: Marking.self) { marking in
                ResultView(marking: marking)
            }
        }
    }
}

struct MarkingRow: View {
    let marking: Marking
    var body: some View {
        HStack(spacing: 12) {
            Text("\(marking.code)")
                .font(.headline)
                .frame(width: 44, height: 44)
                .background(Circle().stroke(marking.recyclable ? .green : .red, lineWidth: 2))
            VStack(alignment: .leading) {
                Text("\(marking.short) · \(marking.material.rawValue)").font(.headline)
                Text(marking.examples).font(.subheadline).foregroundStyle(.secondary)
                    .lineLimit(2)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Код \(marking.code), \(marking.short). \(marking.recyclable ? "Перерабатывается" : "Не перерабатывается")")
    }
}

struct ResultView: View {
    let marking: Marking
    @State private var isMarked = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Ответ — сразу и не только цветом: значок + текст
                Label(marking.recyclable ? "Перерабатывается" : "Не перерабатывается",
                      systemImage: marking.recyclable ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .font(.title2.bold())
                    .foregroundStyle(marking.recyclable ? .green : .red)

                Text("\(marking.code) \(marking.short) — \(marking.title)").font(.headline)
                Text(marking.examples).foregroundStyle(.secondary)

                if marking.recyclable {
                    // После проверки на пользователях кнопка поднята наверх (неделя 9)
                    NavigationLink {
                        PointsListView(preselected: marking.material)
                    } label: {
                        Label("Где сдать рядом", systemImage: "mappin.and.ellipse")
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .buttonStyle(.borderedProminent)
                }

                Text("Как подготовить").font(.headline)
                ForEach(Array(marking.steps.enumerated()), id: \.offset) { index, step in
                    Label(step, systemImage: "\(index + 1).circle")
                }

                if marking.recyclable {
                    Button {
                        isMarked.toggle()
                    } label: {
                        Label(isMarked ? "Добавлено в «Мой вклад»" : "Отложить для сдачи",
                              systemImage: isMarked ? "checkmark" : "tray.and.arrow.down")
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .buttonStyle(.bordered)
                    .disabled(isMarked)
                }
            }
            .padding()
        }
        .navigationTitle("Результат")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack { ResultView(marking: Marking.samples[0]) }
}
