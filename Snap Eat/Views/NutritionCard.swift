import SwiftUI

struct NutritionCard: View {

    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {

        VStack(spacing: 15) {

            Image(systemName: icon)
                .font(.system(size: 28))
                .foregroundStyle(color)

            Text(title)
                .font(.headline)

            Text(value)
                .font(.title3.bold())

        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(
            RoundedRectangle(cornerRadius: 22)
        )
        .shadow(radius: 5)

    }

}
