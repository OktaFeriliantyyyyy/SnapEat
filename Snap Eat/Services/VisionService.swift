import UIKit
import Vision
import CoreML

final class VisionService {

    func classify(
        image: UIImage,
        completion: @escaping (String?) -> Void
    ) {

        guard let cgImage = image.cgImage else {
            completion(nil)
            return
        }

        do {

            let configuration = MLModelConfiguration()

            let mobileNet = try MobileNetV2(
                configuration: configuration
            )

            let model = try VNCoreMLModel(
                for: mobileNet.model
            )

            let request = VNCoreMLRequest(model: model) {
                request,
                error in

                guard let results =
                    request.results as? [VNClassificationObservation],
                      let first = results.first
                else {
                    completion(nil)
                    return
                }

                let food =
                    first.identifier
                        .lowercased()
                        .components(separatedBy: ",")
                        .first

                let map: [String:String] = [
                    "granny smith": "apple",
                    "banana": "banana",
                    "orange": "orange",
                    "pizza": "pizza",
                    "hotdog": "hot dog",
                    "cheeseburger": "burger"
                ]

                let finalFood =
                    map[food ?? ""] ?? food

                print("Detected:", finalFood ?? "Unknown")

                completion(finalFood)
                completion(food)
            }

            let handler =
                VNImageRequestHandler(
                    cgImage: cgImage
                )

            try handler.perform([request])

        } catch {

            print(error)
            completion(nil)
        }
    }
}
