import SwiftUI

// MARK: - Training Request Sheet (Employee → Training Dept)

struct TrainingRequestSheet: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var store = TrainingStore.shared

    @State private var topic = ""
    @State private var details = ""
    @State private var category = "Patient Care"
    @State private var priority: RequestPriority = .medium
    @State private var submittedBy = ""
    @State private var showConfirmation = false

    private let categories = ["Patient Care", "Safety", "Protocols", "Comms", "Mental Health", "Leadership", "Other"]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    headerBanner
                    formCard
                    submitButton
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("Request Training")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
            .alert("Request Submitted!", isPresented: $showConfirmation) {
                Button("Done") { dismiss() }
            } message: {
                Text("Your training request for \"\(topic)\" has been sent to the Training Department.")
            }
        }
    }

    // MARK: Header

    private var headerBanner: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle().fill(AppColors.accent.opacity(0.15)).frame(width: 52, height: 52)
                Image(systemName: "paperplane.fill").font(.title2).foregroundStyle(AppColors.accent)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("Submit a Training Request").font(.headline)
                Text("Your request will be reviewed by the Training Department.")
                    .font(.caption).foregroundStyle(AppColors.subtleText)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    // MARK: Form

    private var formCard: some View {
        VStack(spacing: 0) {
            formRow {
                VStack(alignment: .leading, spacing: 6) {
                    fieldLabel("Training Topic *")
                    TextField("e.g. Pediatric airway management", text: $topic)
                        .textFieldStyle(.plain)
                }
            }
            Divider().padding(.leading, 16)
            formRow {
                VStack(alignment: .leading, spacing: 6) {
                    fieldLabel("Your Name")
                    TextField("Optional — leave blank for anonymous", text: $submittedBy)
                        .textFieldStyle(.plain)
                }
            }
            Divider().padding(.leading, 16)
            formRow {
                VStack(alignment: .leading, spacing: 6) {
                    fieldLabel("Category")
                    Picker("", selection: $category) {
                        ForEach(categories, id: \.self) { Text($0) }
                    }
                    .pickerStyle(.menu)
                    .tint(AppColors.accent)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            Divider().padding(.leading, 16)
            formRow {
                VStack(alignment: .leading, spacing: 10) {
                    fieldLabel("Priority")
                    HStack(spacing: 10) {
                        ForEach(RequestPriority.allCases, id: \.self) { p in
                            priorityChip(p)
                        }
                    }
                }
            }
            Divider().padding(.leading, 16)
            formRow {
                VStack(alignment: .leading, spacing: 6) {
                    fieldLabel("Details / Justification")
                    TextField("Why is this training needed? Any specific scenarios or scenarios encountered?",
                              text: $details, axis: .vertical)
                        .textFieldStyle(.plain)
                        .lineLimit(4...8)
                }
            }
        }
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func formRow<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
    }

    private func fieldLabel(_ text: String) -> some View {
        Text(text).font(.caption).fontWeight(.semibold).foregroundStyle(AppColors.subtleText)
    }

    private func priorityChip(_ p: RequestPriority) -> some View {
        let selected = priority == p
        return Button { priority = p } label: {
            Label(p.rawValue, systemImage: p.icon)
                .font(.caption).fontWeight(.semibold)
                .foregroundStyle(selected ? .white : p.color)
                .padding(.horizontal, 12).padding(.vertical, 6)
                .background(selected ? p.color : p.color.opacity(0.12))
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.25), value: priority)
    }

    // MARK: Submit

    private var submitButton: some View {
        Button {
            submitRequest()
        } label: {
            Label("Submit Request", systemImage: "paperplane.fill")
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(topic.trimmingCharacters(in: .whitespaces).isEmpty
                            ? AppColors.accent.opacity(0.4) : AppColors.accent)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .disabled(topic.trimmingCharacters(in: .whitespaces).isEmpty)
        .animation(.easeInOut, value: topic)
    }

    private func submitRequest() {
        let req = TrainingRequest(
            topic: topic,
            category: category,
            priority: priority,
            details: details,
            submittedAt: Date(),
            status: .pending,
            submittedBy: submittedBy.isEmpty ? "Anonymous" : submittedBy
        )
        store.addRequest(req)
        showConfirmation = true
    }
}

// MARK: - My Requests View

struct MyRequestsView: View {
    @ObservedObject private var store = TrainingStore.shared
    @State private var showNewRequest = false

    var body: some View {
        NavigationStack {
            Group {
                if store.requests.isEmpty {
                    emptyState
                } else {
                    requestList
                }
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("Training Requests")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showNewRequest = true } label: {
                        Image(systemName: "plus.circle.fill").foregroundStyle(AppColors.accent)
                    }
                }
            }
            .sheet(isPresented: $showNewRequest) {
                TrainingRequestSheet()
            }
        }
    }

    private var requestList: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 12) {
                ForEach(store.requests) { req in
                    requestCard(req)
                }
                Spacer(minLength: 40)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
    }

    private func requestCard(_ req: TrainingRequest) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label(req.status.rawValue, systemImage: req.status.icon)
                    .font(.caption).fontWeight(.semibold)
                    .foregroundStyle(req.status.color)
                    .padding(.horizontal, 10).padding(.vertical, 4)
                    .background(req.status.color.opacity(0.12))
                    .clipShape(Capsule())
                Spacer()
                Label(req.priority.rawValue, systemImage: req.priority.icon)
                    .font(.caption2).foregroundStyle(req.priority.color)
            }
            Text(req.topic).font(.subheadline).fontWeight(.semibold)
            if !req.details.isEmpty {
                Text(req.details).font(.caption).foregroundStyle(AppColors.subtleText).lineLimit(2)
            }
            HStack {
                Text(req.category)
                    .font(.caption2).foregroundStyle(AppColors.subtleText)
                    .padding(.horizontal, 8).padding(.vertical, 3)
                    .background(AppColors.surfaceBackground)
                    .clipShape(Capsule())
                Spacer()
                Text(req.submittedAt.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption2).foregroundStyle(AppColors.subtleText)
            }
        }
        .padding(14)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "tray").font(.system(size: 48)).foregroundStyle(AppColors.accent.opacity(0.4))
            Text("No Requests Yet").font(.headline)
            Text("Submit a training request and track its status here.")
                .font(.subheadline).foregroundStyle(AppColors.subtleText)
                .multilineTextAlignment(.center).padding(.horizontal, 40)
            Button { showNewRequest = true } label: {
                Label("New Request", systemImage: "plus.circle.fill")
                    .fontWeight(.semibold)
                    .padding(.horizontal, 28).padding(.vertical, 12)
                    .background(AppColors.accent)
                    .foregroundStyle(.white)
                    .clipShape(Capsule())
            }
            Spacer()
        }
    }
}
