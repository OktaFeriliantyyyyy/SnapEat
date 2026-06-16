import Foundation

final class FatSecretService {

    static let shared = FatSecretService()

    // Ganti jika memakai iPhone fisik
    private let baseURL = "http://127.0.0.1:3000"

    func getNutrition(
        foodName: String,
        completion: @escaping (FoodItem?) -> Void
    ) {

        guard let encoded = foodName.addingPercentEncoding(
            withAllowedCharacters: .urlQueryAllowed
        ) else {

            completion(nil)
            return
        }

        guard let url = URL(
            string: "\(baseURL)/search?food=\(encoded)"
        ) else {

            completion(nil)
            return
        }

        print("Request:")
        print(url.absoluteString)

        URLSession.shared.dataTask(with: url) { data, response, error in

            if let error = error {

                print("Network Error:")
                print(error)

                completion(nil)
                return
            }

            guard let data = data else {

                print("No Data")

                completion(nil)
                return
            }

            print(String(data: data, encoding: .utf8) ?? "")

            do {

                let result = try JSONDecoder().decode(
                    SearchResponse.self,
                    from: data
                )

                if result.found == false {

                    completion(nil)
                    return
                }

                let item = FoodItem(
                    id: result.id ?? "",
                    name: result.name ?? "",
                    calories: Double(result.calories ?? "0") ?? 0,
                    protein_g: Double(result.protein ?? "0") ?? 0,
                    carbohydrates_total_g: Double(result.carbohydrate ?? "0") ?? 0,
                    fat_total_g: Double(result.fat ?? "0") ?? 0
                )
                
                

                completion(item)

            } catch {

                print(error)
                completion(nil)

            }

        }.resume()
    }
}

struct SearchResponse: Codable {

    let found: Bool

    let id: String?
    let name: String?

    let calories: String?
    let protein: String?
    let carbohydrate: String?
    let fat: String?
}
