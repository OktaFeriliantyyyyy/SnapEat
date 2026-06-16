import SwiftUI

struct ResultView: View {

    let food: FoodItem

    var body: some View {

        VStack(spacing: 20) {

            Text(food.name.capitalized)
                .font(.largeTitle)
                .bold()

            Text(
                "\(Int(food.calories)) kcal"
            )
            .font(.title)

            Divider()

            VStack(
                alignment: .leading,
                spacing: 12
            ) {

                Text(
                    "Protein: \(food.protein_g, specifier: "%.1f") g"
                )

                Text(
                    "Carbs: \(food.carbohydrates_total_g, specifier: "%.1f") g"
                )

                Text(
                    "Fat: \(food.fat_total_g, specifier: "%.1f") g"
                )
            }
            .font(.title3)

            Spacer()
        }
        .padding()
        .navigationTitle("Nutrition")
    }
}
