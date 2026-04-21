import SwiftUI

// MARK: - Leadership: Add / Edit Road Closure

struct RoadClosureSheet: View {
    @Binding var isPresented: Bool
    var existing: RoadClosure? = nil
    let onSave: (RoadClosure) -> Void

    @State private var title = ""
    @State private var details = ""
    @State private var affectedArea = ""
    @State private var severity: ClosureSeverity = .moderate
    @State private var addedBy = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Severity") {
                    Picker("Severity", selection: $severity) {
                        ForEach(ClosureSeverity.allCases) { s in
                            Label(s.label, systemImage: s.icon).tag(s)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                Section("Location") {
                    TextField("e.g. River Rd Bridge – NB Lane", text: $title)
                    TextField("Affected area / district", text: $affectedArea)
                }
                Section("Details") {
                    TextField("Describe the closure, lane info, expected duration…",
                              text: $details, axis: .vertical)
                        .lineLimit(3...7)
                }
                Section("Posted By") {
                    TextField("e.g. Shift Supervisor, Captain", text: $addedBy)
                }
            }
            .navigationTitle(existing == nil ? "Add Road Closure" : "Edit Road Closure")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { isPresented = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(existing == nil ? "Post" : "Update") {
                        guard !title.isEmpty else { return }
                        let closure = RoadClosure(
                            id: existing?.id ?? UUID(),
                            title: title,
                            details: details,
                            affectedArea: affectedArea,
                            severity: severity,
                            addedBy: addedBy.isEmpty ? "Leadership" : addedBy,
                            date: existing?.date ?? .now,
                            isActive: true
                        )
                        onSave(closure)
                        isPresented = false
                    }
                    .fontWeight(.semibold)
                    .tint(AppColors.heavyRed)
                    .disabled(title.isEmpty)
                }
            }
            .onAppear {
                if let e = existing {
                    title = e.title
                    details = e.details
                    affectedArea = e.affectedArea
                    severity = e.severity
                    addedBy = e.addedBy
                }
            }
        }
    }
}
