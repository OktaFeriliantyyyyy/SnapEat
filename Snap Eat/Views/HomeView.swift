import SwiftUI
import PhotosUI

struct HomeView: View {

    @State private var selectedItem: PhotosPickerItem?
    @State private var image: UIImage?

    @State private var detectedFood = ""
    @State private var nutrition: FoodItem?

    @State private var isLoading = false

    private let vision = VisionService()
    private let fatSecretService = FatSecretService()

    var body: some View {

        NavigationStack {

            ZStack {

                LinearGradient(
                    colors: [
                        Color.green.opacity(0.15),
                        Color.white
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                ScrollView {

                    VStack(spacing: 25) {

                        //------------------------------------------------
                        // HEADER
                        //------------------------------------------------

                        VStack(spacing: 10) {

                            Image(systemName: "fork.knife.circle.fill")
                                .font(.system(size: 65))
                                .foregroundStyle(.green)

                            Text("SnapEat")
                                .font(.largeTitle.bold())

                            Text("AI Food Nutrition Scanner")
                                .foregroundStyle(.secondary)

                        }

                        //------------------------------------------------
                        // IMAGE
                        //------------------------------------------------

                        ZStack {

                            RoundedRectangle(cornerRadius: 25)
                                .fill(.white)
                                .shadow(radius: 8)

                            if let image {

                                Image(uiImage: image)
                                    .resizable()
                                    .scaledToFit()
                                    .clipShape(
                                        RoundedRectangle(cornerRadius: 20)
                                    )
                                    .padding()

                            } else {

                                VStack(spacing: 12) {

                                    Image(systemName: "photo")
                                        .font(.system(size: 60))
                                        .foregroundStyle(.gray)

                                    Text("Choose Food Image")
                                        .foregroundStyle(.secondary)

                                }

                            }

                        }
                        .frame(height: 280)

                        //------------------------------------------------
                        // LOADING
                        //------------------------------------------------

                        if isLoading {

                            ProgressView()

                            Text("Analyzing food...")
                                .foregroundStyle(.secondary)

                        }

                        //------------------------------------------------
                        // DETECTION
                        //------------------------------------------------

                        if !detectedFood.isEmpty {

                            HStack {

                                Image(systemName: "checkmark.seal.fill")
                                    .foregroundStyle(.green)

                                Text(detectedFood.capitalized)
                                    .font(.title2.bold())

                                Spacer()

                            }
                            .padding()
                            .background(.ultraThinMaterial)
                            .clipShape(
                                RoundedRectangle(cornerRadius: 20)
                            )
                            .transition(.move(edge: .bottom))

                        }

                        //------------------------------------------------
                        // NUTRITION
                        //------------------------------------------------

                        if let food = nutrition {

                            VStack(alignment: .leading, spacing: 15) {

                                Text("Nutrition Facts")
                                    .font(.title2.bold())

                                LazyVGrid(columns: [

                                    GridItem(.flexible()),
                                    GridItem(.flexible())

                                ], spacing: 15) {

                                    NutritionCard(
                                        title: "Calories",
                                        value: "\(Int(food.calories)) kcal",
                                        icon: "flame.fill",
                                        color: .orange
                                    )

                                    NutritionCard(
                                        title: "Protein",
                                        value: String(format: "%.2f g", food.protein_g),
                                        icon: "figure.strengthtraining.traditional",
                                        color: .blue
                                    )

                                    NutritionCard(
                                        title: "Carbs",
                                        value: String(format: "%.2f g", food.carbohydrates_total_g),
                                        icon: "leaf.fill",
                                        color: .purple
                                    )

                                    NutritionCard(
                                        title: "Fat",
                                        value: String(format: "%.2f g", food.fat_total_g),
                                        icon: "drop.fill",
                                        color: .yellow
                                    )

                                }

                            }
                            .transition(.opacity)

                        }

                        //------------------------------------------------
                        // BUTTON
                        //------------------------------------------------

                        PhotosPicker(
                            selection: $selectedItem,
                            matching: .images
                        ) {

                            HStack {

                                Image(systemName: "camera.fill")

                                Text("Choose Photo")
                                    .bold()

                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(.green)
                            .foregroundStyle(.white)
                            .clipShape(
                                Capsule()
                            )

                        }

                    }
                    .padding()

                }

            }
            .navigationBarHidden(true)
            .onChange(of: selectedItem) { _, newValue in

                Task {

                    guard let data = try? await newValue?.loadTransferable(type: Data.self),
                          let uiImage = UIImage(data: data)
                    else { return }

                    image = uiImage

                    detectedFood = ""
                    nutrition = nil

                    isLoading = true

                    vision.classify(image: uiImage) { prediction in

                        guard let prediction else {

                            DispatchQueue.main.async {
                                isLoading = false
                            }

                            return
                        }

                        DispatchQueue.main.async {

                            withAnimation {

                                detectedFood = prediction

                            }

                            fatSecretService.getNutrition(foodName: prediction) { item in

                                DispatchQueue.main.async {

                                    withAnimation(.spring()) {

                                        nutrition = item
                                        isLoading = false

                                    }

                                }

                            }

                        }

                    }

                }

            }

        }

    }

}
