import UIKit
import Social

class ShareViewController: UIViewController {

    @IBOutlet weak var imageView: UIImageView!

    override func viewDidLoad() {
        super.viewDidLoad()

        // Handle shared content
        if let inputItems = extensionContext?.inputItems as? [NSExtensionItem] {
            for item in inputItems {
                handleSharedContent(item: item)
            }
        }
    }

    private func handleSharedContent(item: NSExtensionItem) {
        if let attachments = item.attachments {
            for attachment in attachments {
                // Handle images
                if attachment.hasItemConformingToTypeIdentifier("public.image") {
                    attachment.loadItem(forTypeIdentifier: "public.image") { (data, error) in
                        DispatchQueue.main.async {
                            if let url = data as? URL {
                                self.saveSharedData(url: url, type: "image")
                            } else if let image = data as? UIImage {
                                self.saveSharedImage(image: image)
                            }
                        }
                    }
                }
                // Handle videos
                else if attachment.hasItemConformingToTypeIdentifier("public.movie") {
                    attachment.loadItem(forTypeIdentifier: "public.movie") { (data, error) in
                        DispatchQueue.main.async {
                            if let url = data as? URL {
                                self.saveSharedData(url: url, type: "video")
                            }
                        }
                    }
                }
                // Handle files
                else if attachment.hasItemConformingToTypeIdentifier("public.file-url") {
                    attachment.loadItem(forTypeIdentifier: "public.file-url") { (data, error) in
                        DispatchQueue.main.async {
                            if let url = data as? URL {
                                self.saveSharedData(url: url, type: "file")
                            }
                        }
                    }
                }
                // Handle text/URLs
                else if attachment.hasItemConformingToTypeIdentifier("public.url") {
                    attachment.loadItem(forTypeIdentifier: "public.url") { (data, error) in
                        DispatchQueue.main.async {
                            if let url = data as? URL {
                                self.saveSharedData(url: url, type: "url")
                            }
                        }
                    }
                }
            }
        }
    }

    private func saveSharedImage(image: UIImage) {
        if let data = image.jpegData(compressionQuality: 0.8),
           let directory = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.com.ronniecutamora.movie_app") {
            let filename = "shared_\(UUID().uuidString).jpg"
            let filepath = directory.appendingPathComponent(filename)

            do {
                try data.write(to: filepath)
                saveSharedMetadata(filename: filename, type: "image")
                completeRequest()
            } catch {
                print("Error saving image: \(error)")
                extensionContext?.completeRequest(returningItems: [], completionHandler: nil)
            }
        }
    }

    private func saveSharedData(url: URL, type: String) {
        if let directory = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.com.ronniecutamora.movie_app") {
            let filename = "shared_\(UUID().uuidString)_\(url.lastPathComponent)"
            let filepath = directory.appendingPathComponent(filename)

            do {
                if url.isFileURL {
                    try FileManager.default.copyItem(at: url, to: filepath)
                } else {
                    // For URLs, just store the URL as text
                    try url.absoluteString.write(to: filepath, atomically: true, encoding: .utf8)
                }
                saveSharedMetadata(filename: filename, type: type)
                completeRequest()
            } catch {
                print("Error saving file: \(error)")
                extensionContext?.completeRequest(returningItems: [], completionHandler: nil)
            }
        }
    }

    private func saveSharedMetadata(filename: String, type: String) {
        if let directory = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.com.ronniecutamora.movie_app") {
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
    }

    private func completeRequest() {
        extensionContext?.completeRequest(returningItems: [], completionHandler: nil)
    }

    @IBAction func done() {
        extensionContext?.completeRequest(returningItems: [], completionHandler: nil)
    }
}
