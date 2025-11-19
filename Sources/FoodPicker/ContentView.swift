import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @StateObject private var model = FoodModel()
    @State private var isImporting: Bool = false
    
    var body: some View {
        VStack(spacing: 25) {
            Text("Food Picker")
                .font(.system(size: 48, weight: .bold))
                .padding(.top)
            
            if let error = model.errorMessage {
                Text(error)
                    .foregroundColor(.red)
                    .font(.title2)
                    .padding()
            }
            
            if model.categories.isEmpty {
                ScrollView {
                    VStack(spacing: 30) {
                    Text("Select a CSV or TSV file to get started")
                        .font(.title)
                        .foregroundColor(.secondary)
                    
                    // Example Table with Gridlines
                    VStack(spacing: 0) {
                        Text("Example Format:")
                            .font(.title2.bold())
                            .foregroundColor(.secondary)
                            .padding(.bottom, 10)
                        
                        VStack(spacing: 0) {
                            // Header
                            HStack(spacing: 0) {
                                Text("Main Course").bold().frame(maxWidth: .infinity).padding()
                                Divider()
                                Text("Side Dish").bold().frame(maxWidth: .infinity).padding()
                                Divider()
                                Text("Dessert").bold().frame(maxWidth: .infinity).padding()
                            }
                            .font(.title3)
                            .background(Color.gray.opacity(0.2))
                            
                            Divider()
                            
                            // Row 1
                            HStack(spacing: 0) {
                                Text("Steak").frame(maxWidth: .infinity).padding()
                                Divider()
                                Text("Mashed Potatoes").frame(maxWidth: .infinity).padding()
                                Divider()
                                Text("Ice Cream").frame(maxWidth: .infinity).padding()
                            }
                            .font(.title3)
                            
                            Divider()
                            
                            // Row 2
                            HStack(spacing: 0) {
                                Text("Salmon").frame(maxWidth: .infinity).padding()
                                Divider()
                                Text("Roasted Veggies").frame(maxWidth: .infinity).padding()
                                Divider()
                                Text("Cheesecake").frame(maxWidth: .infinity).padding()
                            }
                            .font(.title3)
                        }
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.gray.opacity(0.5), lineWidth: 1)
                        )
                    }
                    .frame(maxWidth: 500) // Constrain width
                    .padding(.horizontal)
                    
                    Button("Select File") {
                        isImporting = true
                    }
                    .font(.title2)
                    .padding()

                }
                .padding()
            }
        } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        ForEach(model.categories, id: \.self) { category in
                            HStack {
                                Text(category + ":")
                                    .font(.title2.weight(.semibold))
                                Spacer()
                                if let result = model.selectedResult[category] {
                                    Text(result)
                                        .font(.system(size: 28, weight: .bold, design: .rounded))
                                        .foregroundColor(.primary)
                                } else {
                                    Text("-")
                                        .font(.title2)
                                        .foregroundColor(.secondary)
                                }
                            }
                            .padding(.horizontal)
                            Divider()
                        }
                    }
                    .padding()
                }
                
                Button(action: {
                    withAnimation {
                        model.pickRandomMeal()
                    }
                }) {
                    Text("Decide for me!")
                        .font(.largeTitle)
                        .padding()
                        .frame(minWidth: 300)
                }
                .buttonStyle(.borderedProminent)
                .padding(.bottom)
                
                Button("Load Different File") {
                    isImporting = true
                }
                .font(.title2)
                .buttonStyle(.link)
                .padding(.bottom)
            }
        }
        #if os(macOS)
        .frame(minWidth: 600, minHeight: 700)
        #endif
        .fileImporter(
            isPresented: $isImporting,
            allowedContentTypes: [UTType.commaSeparatedText, UTType.tabSeparatedText, UTType.plainText],
            allowsMultipleSelection: false
        ) { result in
            do {
                guard let selectedFile: URL = try result.get().first else { return }
                if selectedFile.startAccessingSecurityScopedResource() {
                    defer { selectedFile.stopAccessingSecurityScopedResource() }
                    model.loadFile(at: selectedFile)
                } else {
                    model.errorMessage = "Permission denied to access file."
                }
            } catch {
                model.errorMessage = "Error selecting file: \(error.localizedDescription)"
            }
        }
    }
}
