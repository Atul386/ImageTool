//
//  CompressorViewController.swift
//  ImageTool
//
//  Created by Vishal Kamble on 07/10/25.
//

import UIKit
import Photos

class CompressorViewController: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate {

    private let originalImageView = UIImageView()
    private let compressedImageView = UIImageView()
    private let qualitySlider = UISlider()
    private let qualityLabel = UILabel()
    private let formatSegment = UISegmentedControl(items: ["JPEG", "PNG"])
    private let widthField = UITextField()
    private let heightField = UITextField()
    private let compressButton = UIButton(type: .system)
    private let saveButton = UIButton(type: .system)

    private var originalImage: UIImage?
    private var compressedImage: UIImage?

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "🗜️ Image Compressor"
        view.backgroundColor = .systemBackground
        setupUI()
    }

    private func setupUI() {
        let pickButton = UIButton(type: .system)
        pickButton.setTitle("📸 Pick Image", for: .normal)
        pickButton.titleLabel?.font = .boldSystemFont(ofSize: 18)
        pickButton.backgroundColor = .systemBlue
        pickButton.setTitleColor(.white, for: .normal)
        pickButton.layer.cornerRadius = 10
        pickButton.heightAnchor.constraint(equalToConstant: 50).isActive = true
        pickButton.addTarget(self, action: #selector(pickImage), for: .touchUpInside)

        originalImageView.contentMode = .scaleAspectFit
        originalImageView.layer.borderColor = UIColor.gray.cgColor
        originalImageView.layer.borderWidth = 1
        originalImageView.layer.cornerRadius = 8
        originalImageView.clipsToBounds = true

        compressedImageView.contentMode = .scaleAspectFit
        compressedImageView.layer.borderColor = UIColor.gray.cgColor
        compressedImageView.layer.borderWidth = 1
        compressedImageView.layer.cornerRadius = 8
        compressedImageView.clipsToBounds = true

        qualityLabel.text = "Quality: 80%"
        qualitySlider.minimumValue = 1
        qualitySlider.maximumValue = 100
        qualitySlider.value = 80
        qualitySlider.addTarget(self, action: #selector(qualityChanged), for: .valueChanged)

        formatSegment.selectedSegmentIndex = 0

        widthField.placeholder = "Max Width (e.g. 1920)"
        heightField.placeholder = "Max Height (e.g. 1080)"
        [widthField, heightField].forEach {
            $0.borderStyle = .roundedRect
            $0.keyboardType = .numberPad
        }

        compressButton.setTitle("🔧 Compress", for: .normal)
        compressButton.titleLabel?.font = .boldSystemFont(ofSize: 18)
        compressButton.backgroundColor = .systemGreen
        compressButton.setTitleColor(.white, for: .normal)
        compressButton.layer.cornerRadius = 10
        compressButton.heightAnchor.constraint(equalToConstant: 50).isActive = true
        compressButton.addTarget(self, action: #selector(compressImage), for: .touchUpInside)

        saveButton.setTitle("💾 Save Image", for: .normal)
        saveButton.titleLabel?.font = .boldSystemFont(ofSize: 18)
        saveButton.backgroundColor = .systemOrange
        saveButton.setTitleColor(.white, for: .normal)
        saveButton.layer.cornerRadius = 10
        saveButton.heightAnchor.constraint(equalToConstant: 50).isActive = true
        saveButton.addTarget(self, action: #selector(saveCompressedImage), for: .touchUpInside)
        saveButton.isHidden = true

        let stack = UIStackView(arrangedSubviews: [
            pickButton,
            createLabel("Original vs Compressed"),
            createPreviewStack(),
            qualityLabel,
            qualitySlider,
            createLabel("Output Format"),
            formatSegment,
            widthField,
            heightField,
            compressButton,
            saveButton
        ])
        stack.axis = .vertical
        stack.spacing = 14
        stack.translatesAutoresizingMaskIntoConstraints = false

        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        scrollView.addSubview(stack)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            stack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor, constant: -20),
            stack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor)
        ])
    }

    private func createLabel(_ text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = .boldSystemFont(ofSize: 18)
        label.textAlignment = .center
        return label
    }

    private func createPreviewStack() -> UIStackView {
        let stack = UIStackView(arrangedSubviews: [originalImageView, compressedImageView])
        stack.axis = .horizontal
        stack.spacing = 10
        stack.distribution = .fillEqually
        stack.heightAnchor.constraint(equalToConstant: 200).isActive = true
        return stack
    }

    @objc private func pickImage() {
        let picker = UIImagePickerController()
        picker.delegate = self
        picker.sourceType = .photoLibrary
        present(picker, animated: true)
    }

    @objc private func qualityChanged() {
        let value = Int(qualitySlider.value)
        qualityLabel.text = "Quality: \(value)%"
    }

    @objc private func compressImage() {
        guard let image = originalImage else { return }

        let quality = CGFloat(qualitySlider.value / 100)
        let format = formatSegment.selectedSegmentIndex == 0 ? "jpeg" : "png"

        var targetImage = image
        if let w = Int(widthField.text ?? ""), let h = Int(heightField.text ?? ""), w > 0 && h > 0 {
            targetImage = resizeImage(image: image, targetSize: CGSize(width: w, height: h))
        }

        var compressedData: Data?
        if format == "jpeg" {
            compressedData = targetImage.jpegData(compressionQuality: quality)
        } else {
            compressedData = targetImage.pngData()
        }

        if let data = compressedData, let uiImage = UIImage(data: data) {
            compressedImage = uiImage
            compressedImageView.image = uiImage
            saveButton.isHidden = false

            let origSize = Double(image.jpegData(compressionQuality: 1)?.count ?? 0) / 1024.0
            let newSize = Double(data.count) / 1024.0
            showAlert(title: "Compression Done",
                      message: String(format: "Original: %.1f KB\nCompressed: %.1f KB", origSize, newSize))
        }
    }

    private func resizeImage(image: UIImage, targetSize: CGSize) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: targetSize)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }
    }

    @objc private func saveCompressedImage() {
        guard let image = compressedImage else { return }
        UIImageWriteToSavedPhotosAlbum(image, self, #selector(saveCompleted(_:didFinishSavingWithError:contextInfo:)), nil)
    }

    @objc private func saveCompleted(_ image: UIImage, didFinishSavingWithError error: Error?, contextInfo: UnsafeRawPointer) {
        if let error = error {
            showAlert(title: "Error", message: error.localizedDescription)
        } else {
            showAlert(title: "Saved", message: "Compressed image saved to Photos.")
        }
    }

    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    // MARK: - UIImagePickerControllerDelegate
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
        picker.dismiss(animated: true)
        if let image = info[.originalImage] as? UIImage {
            originalImage = image
            originalImageView.image = image
        }
    }
}
