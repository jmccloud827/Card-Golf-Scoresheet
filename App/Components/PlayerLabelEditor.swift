import OSLog
import PhotosUI
import SwiftUI

struct PlayerLabelEditor: View {
    @Bindable var player: Player

    @State private var photo: PhotosPickerItem?
    @State private var showCamera = false
    @State private var showPhotosPicker = false
    @State private var showDialog = false

    var body: some View {
        HStack {
            Button {
                showDialog = true
            } label: {
                image
                    .frame(width: 75, height: 75)
                    .foregroundStyle(.foreground)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Change Photo")
            .accessibilityValue(player.name)

            TextField("Name", text: $player.name)
        }
        .confirmationDialog("Change Photo", isPresented: $showDialog, titleVisibility: .visible) {
            Button("Take Photo") {
                showCamera = true
            }

            Button("Choose from Library") {
                showPhotosPicker = true
            }
        }
        .photosPicker(isPresented: $showPhotosPicker, selection: $photo, matching: .images)
        .task(id: photo) {
            await loadPickedPhoto()
        }
        // swiftlint:disable:next sheet_is_presented - the camera shows no data
        .fullScreenCover(isPresented: $showCamera) {
            cameraView
        }
    }

    /// Loads the photo chosen in the library, scaled down for storage.
    private func loadPickedPhoto() async {
        guard let photo else {
            return
        }
        do {
            guard let data = try await photo.loadTransferable(type: Data.self),
                  let picture = await UIImage.avatarData(from: data) else {
                Logger.photos.error("The chosen photo couldn't be read as an image")
                return
            }
            withAnimation {
                player.picture = picture
            }
        } catch {
            Logger.photos.error("Couldn't load the chosen photo: \(error.localizedDescription)")
        }
    }

    private var image: some View {
        PlayerImage(player: player)
    }
    
    private var cameraView: some View {
        CameraView(sourceType: .camera) { uiImage in
            guard let uiImage else {
                return
            }
            // Bridges the UIKit delegate callback to the async resize (CONC-005).
            Task {
                guard let picture = await UIImage.avatarData(from: uiImage) else {
                    Logger.photos.error("The camera photo couldn't be processed")
                    return
                }
                withAnimation {
                    player.picture = picture
                }
            }
        }
        .ignoresSafeArea()
    }
}

private struct CameraView: UIViewControllerRepresentable {
    @Environment(\.dismiss) var dismiss
    
    var sourceType: UIImagePickerController.SourceType
    var onDidFinish: (UIImage?) -> Void = { _ in }
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let imagePicker = UIImagePickerController()
        imagePicker.sourceType = sourceType
        imagePicker.delegate = context.coordinator
        return imagePicker
    }
    
    func updateUIViewController(_: UIImagePickerController, context _: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }
}

private final class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
    var parent: CameraView
    
    init(parent: CameraView) {
        self.parent = parent
    }
    
    func imagePickerController(_: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
        guard let selectedImage = info[.originalImage] as? UIImage else {
            return
        }
        self.parent.onDidFinish(selectedImage)
        self.parent.dismiss()
    }
}

#Preview {
    List {
        PlayerLabelEditor(player: .example1)
    }
}
