import SwiftUI

struct HomeTeachingView: View {
    @EnvironmentObject private var viewModel: TeachingViewModel

    var body: some View {
        List(viewModel.movements) { movement in
            NavigationLink(value: movement) {
                HStack {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(movement.name)
                            .font(.headline)
                        Text("难度 \(movement.level) · \(movement.duration) 秒")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.footnote)
                        .foregroundStyle(.tertiary)
                }
                .padding(.vertical, 6)
            }
        }
        .navigationTitle("太极教学")
        .navigationDestination(for: TaijiMovement.self) { movement in
            MovementDetailView(movement: movement)
        }
    }
}
