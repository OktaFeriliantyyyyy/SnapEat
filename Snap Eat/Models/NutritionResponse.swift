import Foundation

struct NutritionResponse: Codable {
    let items: [FoodItem]
}

struct FoodItem: Codable {

    let id: String

    let name: String

    let calories: Double

    let protein_g: Double

    let carbohydrates_total_g: Double

    let fat_total_g: Double
}
