import UIKit

class ShareViewController: UIViewController {

    private let dispatchGroup = DispatchGroup()

    override func viewDidLoad() {
        super.viewDidLoad()

        // Set simple background
        view.backgroundColor = .systemBackground

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.processSharedContent()
        }
    }

    private func processSharedContent() {
        // Handle shared content
        guard let inputItems = extensionContext?.inputItems as? [NSExtensionItem], !inputItems.isEmpty else {
            self.completeRequest()
            return
        }

        // Process all items
        for item in inputItems {
            handleSharedContent(item: item)
        }

        // Complete after all items are processed
        dispatchGroup.notify(queue: .main) {
            // Small delay to ensure all file operations complete
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                self.completeRequest()
            }
        }
    }

    private func handleSharedContent(item: NSExtensionItem) {
        guard let attachments = item.attachments else { return }

        for attachment in attachments {
            dispatchGroup.enter()

            // Handle images
            if attachment.hasItemConformingToTypeIdentifier("public.image") {
                attachment.loadItem(forTypeIdentifier: "public.image") { (data, error) in
                    if let url = data as? URL {
                        self.saveSharedData(url: url, type: "image")
                    } else if let image = data as? UIImage {
                        self.saveSharedImage(image: image)
                    } else {
                        self.dispatchGroup.leave()
                    }
                }
            }
            // Handle videos
            else if attachment.hasItemConformingToTypeIdentifier("public.movie") {
                attachment.loadItem(forTypeIdentifier: "public.movie") { (data, error) in
                    if let url = data as? URL {
                        self.saveSharedData(url: url, type: "video")
                    } else {
                        self.dispatchGroup.leave()
                    }
                }
            }
            // Handle files
            else if attachment.hasItemConformingToTypeIdentifier("public.file-url") {
                attachment.loadItem(forTypeIdentifier: "public.file-url") { (data, error) in
                    if let url = data as? URL {
                        self.saveSharedData(url: url, type: "file")
                    } else {
                        self.dispatchGroup.leave()
                    }
                }
            }
            // Handle text/URLs
            else if attachment.hasItemConformingToTypeIdentifier("public.url") {
                attachment.loadItem(forTypeIdentifier: "public.url") { (data, error) in
                    if let url = data as? URL {
                        self.saveSharedData(url: url, type: "url")
                    } else {
                        self.dispatchGroup.leave()
                    }
                }
            }
            else {
                dispatchGroup.leave()
            }
        }
    }

    private func saveSharedImage(image: UIImage) {
        guard let data = image.jpegData(compressionQuality: 0.8),
              let directory = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.com.ronniecutamora.movie_app") else {
            dispatchGroup.leave()
            return
        }

        let filename = "shared_\(UUID().uuidString).jpg"
        let filepath = directory.appendingPathComponent(filename)

        do {
            try data.write(to: filepath)
            saveSharedMetadata(filename: filename, type: "image")
        } catch {
            print("Error saving image: \(error)")
        }
        dispatchGroup.leave()
    }

    private func saveSharedData(url: URL, type: String) {
        guard let directory = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.com.ronniecutamora.movie_app") else {
            dispatchGroup.leave()
            return
        }

        let filename = "shared_\(UUID().uuidString)_\(url.lastPathComponent)"
        let filepath = directory.appendingPathComponent(filename)

        do {
            if url.isFileURL {
                try FileManager.default.copyItem(at: url, to: filepath)
            } else {
                try url.absoluteString.write(to: filepath, atomically: true, encoding: .utf8)
            }
            saveSharedMetadata(filename: filename, type: type)
        } catch {
            print("Error saving file: \(error)")
        }
        dispatchGroup.leave()
    }

    private func saveSharedMetadata(filename: String, type: String) {
        guard let directory = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.com.ronniecutamora.movie_app") else {
            return
        }

        let metadataPath = directory.appendingPathComponent("shared_metadata.txt")
        let metadata = "\(filename),\(type),\(Date().timeIntervalSince1970)\n"

        if FileManager.default.fileExists(atPath: metadataPath.path) {
            if let current = try? String(contentsOf: metadataPath, encoding: .utf8) {
                try? (current + metadata).write(to: metadataPath, atomically: true, encoding: .utf8)
            }
        } else {
            try? metadata.write(to: metadataPath, atomically: true, encoding: .utf8)
        }
    }

    private func completeRequest() {
        extensionContext?.completeRequest(returningItems: [], completionHandler: nil)
    }

}
