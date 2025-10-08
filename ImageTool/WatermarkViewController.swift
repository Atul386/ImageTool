//
//  WatermarkViewController.swift
//  ImageTool
//
//  Created by Vishal Kamble on 07/10/25.
//

import UIKit
import Photos

class WatermarkViewController: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate {

    private let mainImageView = UIImageView()
    private let watermarkTextField = UITextField()
    private let opacitySlider = UISlider()
    private let opacityLabel = UILabel()
    private let positionSegment = UISegmentedControl(items: ["↖︎", "↗︎", "↙︎", "↘︎", "◎"])
    private let addWatermarkButton = UIButton(type: .system)
    private let saveButton = UIButton(type: .system)
    private let pickLogoButton = UIButton(type: .system)
    
    private var baseImage: UIImage?
    private var logoImage: UIImage?
    private var finalImage: UIImage?

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "💧 Watermark Tool"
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
        pickButton.addTarget(self, action: #selector(pickMainImage), for: .touchUpInside)

        mainImageView.contentMode = .scaleAspectFit
        mainImageView.layer.borderWidth = 1
        mainImageView.layer.borderColor = UIColor.gray.cgColor
        mainImageView.layer.cornerRadius = 10
        mainImageView.clipsToBounds = true
        mainImageView.heightAnchor.constraint(equalToConstant: 280).isActive = true

        watermarkTextField.placeholder = "Enter watermark text (optional)"
        watermarkTextField.borderStyle = .roundedRect
        watermarkTextField.autocapitalizationType = .none

        pickLogoButton.setTitle("🖼️ Pick Logo (optional)", for: .normal)
        pickLogoButton.backgroundColor = .systemPurple
        pickLogoButton.setTitleColor(.white, for: .normal)
        pickLogoButton.layer.cornerRadius = 10
        pickLogoButton.heightAnchor.constraint(equalToConstant: 45).isActive = true
        pickLogoButton.addTarget(self, action: #selector(pickLogoImage), for: .touchUpInside)

        opacityLabel.text = "Opacity: 70%"
        opacitySlider.minimumValue = 0
        opacitySlider.maximumValue = 100
        opacitySlider.value = 70
        opacitySlider.addTarget(self, action: #selector(opacityChanged), for: .valueChanged)

        positionSegment.selectedSegmentIndex = 4 // Center by default

        addWatermarkButton.setTitle("💧 Add Watermark", for: .normal)
        addWatermarkButton.titleLabel?.font = .boldSystemFont(ofSize: 18)
        addWatermarkButton.backgroundColor = .systemGreen
        addWatermarkButton.setTitleColor(.white, for: .normal)
        addWatermarkButton.layer.cornerRadius = 10
        addWatermarkButton.heightAnchor.constraint(equalToConstant: 50).isActive = true
        addWatermarkButton.addTarget(self, action: #selector(applyWatermark), for: .touchUpInside)

        saveButton.setTitle("💾 Save Image", for: .normal)
        saveButton.titleLabel?.font = .boldSystemFont(ofSize: 18)
        saveButton.backgroundColor = .systemOrange
        saveButton.setTitleColor(.white, for: .normal)
        saveButton.layer.cornerRadius = 10
        saveButton.heightAnchor.constraint(equalToConstant: 50).isActive = true
        saveButton.addTarget(self, action: #selector(saveImage), for: .touchUpInside)
        saveButton.isHidden = true

        let stack = UIStackView(arrangedSubviews: [
            pickButton,
            mainImageView,
            watermarkTextField,
            pickLogoButton,
            opacityLabel,
            opacitySlider,
            createLabel("Position"),
            positionSegment,
            addWatermarkButton,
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

    @objc private func opacityChanged() {
        let value = Int(opacitySlider.value)
        opacityLabel.text = "Opacity: \(value)%"
    }

    @objc private func pickMainImage() {
        showImagePicker(tag: 0)
    }

    @objc private func pickLogoImage() {
        showImagePicker(tag: 1)
    }

    private func showImagePicker(tag: Int) {
        let picker = UIImagePickerController()
        picker.delegate = self
        picker.sourceType = .photoLibrary
        picker.view.tag = tag
        present(picker, animated: true)
    }

    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
        picker.dismiss(animated: true)
        guard let image = info[.originalImage] as? UIImage else { return }
        if picker.view.tag == 0 {
            baseImage = image
            mainImageView.image = image
        } else {
            logoImage = image
            pickLogoButton.setTitle("✅ Logo Selected", for: .normal)
            pickLogoButton.backgroundColor = .systemTeal
        }
    }

    @objc private func applyWatermark() {
        guard let image = baseImage else {
            showAlert(title: "Error", message: "Please select a base image first.")
            return
        }

        let text = watermarkTextField.text ?? ""
        let opacity = CGFloat(opacitySlider.value / 100)
        let positionIndex = positionSegment.selectedSegmentIndex

        let renderer = UIGraphicsImageRenderer(size: image.size)
        let final = renderer.image { ctx in
            image.draw(in: CGRect(origin: .zero, size: image.size))

            if let logo = logoImage {
                let logoSize = CGSize(width: image.size.width * 0.25, height: image.size.width * 0.25)
                let logoRect = positionRect(for: positionIndex, imageSize: image.size, watermarkSize: logoSize)
                logo.draw(in: logoRect, blendMode: .normal, alpha: opacity)
            }

            if !text.isEmpty {
                let attributes: [NSAttributedString.Key: Any] = [
                    .font: UIFont.boldSystemFont(ofSize: image.size.width * 0.05),
                    .foregroundColor: UIColor.white.withAlphaComponent(opacity),
                    .shadow: NSShadow()
                ]
                let textSize = text.size(withAttributes: attributes)
                let textRect = positionRect(for: positionIndex, imageSize: image.size, watermarkSize: textSize)
                text.draw(in: textRect, withAttributes: attributes)
            }
        }

        finalImage = final
        mainImageView.image = final
        saveButton.isHidden = false
        showAlert(title: "Watermark Added", message: "Preview updated. Tap Save to store image.")
    }

    private func positionRect(for index: Int, imageSize: CGSize, watermarkSize: CGSize) -> CGRect {
        let margin: CGFloat = 20
        switch index {
        case 0: // Top-left
            return CGRect(x: margin, y: margin, width: watermarkSize.width, height: watermarkSize.height)
        case 1: // Top-right
            return CGRect(x: imageSize.width - watermarkSize.width - margin, y: margin, width: watermarkSize.width, height: watermarkSize.height)
        case 2: // Bottom-left
            return CGRect(x: margin, y: imageSize.height - watermarkSize.height - margin, width: watermarkSize.width, height: watermarkSize.height)
        case 3: // Bottom-right
            return CGRect(x: imageSize.width - watermarkSize.width - margin, y: imageSize.height - watermarkSize.height - margin, width: watermarkSize.width, height: watermarkSize.height)
        default: // Center
            return CGRect(x: (imageSize.width - watermarkSize.width)/2, y: (imageSize.height - watermarkSize.height)/2, width: watermarkSize.width, height: watermarkSize.height)
        }
    }

    @objc private func saveImage() {
        guard let image = finalImage else { return }
        UIImageWriteToSavedPhotosAlbum(image, self, #selector(saveCompleted(_:didFinishSavingWithError:contextInfo:)), nil)
    }

    @objc private func saveCompleted(_ image: UIImage, didFinishSavingWithError error: Error?, contextInfo: UnsafeRawPointer) {
        if let error = error {
            showAlert(title: "Error", message: error.localizedDescription)
        } else {
            showAlert(title: "Saved", message: "Watermarked image saved to Photos.")
        }
    }

    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
