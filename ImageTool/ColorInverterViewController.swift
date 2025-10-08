//
//  ColorInverterViewController.swift
//  ImageTool
//
//  Created by Vishal Kamble on 07/10/25.
//

import UIKit

class ColorInverterViewController: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate {

    private var imageView = UIImageView()
    private var pickButton = UIButton(type: .system)
    private var saveButton = UIButton(type: .system)
    private var currentImage: UIImage?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupUI()
    }

    private func setupUI() {
        imageView.contentMode = .scaleAspectFit
        imageView.backgroundColor = .secondarySystemBackground
        imageView.layer.borderWidth = 1
        imageView.layer.borderColor = UIColor.systemGray4.cgColor
        view.addSubview(imageView)
        imageView.translatesAutoresizingMaskIntoConstraints = false

        pickButton.setTitle("Pick Image", for: .normal)
        pickButton.addTarget(self, action: #selector(pickImage), for: .touchUpInside)
        view.addSubview(pickButton)
        pickButton.translatesAutoresizingMaskIntoConstraints = false

        saveButton.setTitle("Save Inverted", for: .normal)
        saveButton.addTarget(self, action: #selector(saveImage), for: .touchUpInside)
        view.addSubview(saveButton)
        saveButton.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            imageView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            imageView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            imageView.heightAnchor.constraint(equalTo: view.heightAnchor, multiplier: 0.5),

            pickButton.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 16),
            pickButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            saveButton.topAnchor.constraint(equalTo: pickButton.bottomAnchor, constant: 16),
            saveButton.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }

    @objc private func pickImage() {
        let picker = UIImagePickerController()
        picker.delegate = self
        picker.sourceType = .photoLibrary
        present(picker, animated: true)
    }

    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        picker.dismiss(animated: true)
        if let img = info[.originalImage] as? UIImage {
            currentImage = img
            imageView.image = invertImage(img)
        }
    }

    private func invertImage(_ image: UIImage) -> UIImage? {
        guard let cg = image.cgImage else { return nil }
        let ci = CIImage(cgImage: cg)
        let filter = CIFilter(name: "CIColorInvert")
        filter?.setValue(ci, forKey: kCIInputImageKey)
        let context = CIContext(options: nil)
        if let output = filter?.outputImage, let cgimg = context.createCGImage(output, from: output.extent) {
            return UIImage(cgImage: cgimg)
        }
        return image
    }

    @objc private func saveImage() {
        guard let img = imageView.image else { return }
        UIImageWriteToSavedPhotosAlbum(img, self, #selector(saved(_:didFinishSavingWithError:contextInfo:)), nil)
    }

    @objc private func saved(_ image: UIImage, didFinishSavingWithError error: Error?, contextInfo: UnsafeRawPointer) {
        let alert = UIAlertController(title: error == nil ? "Saved" : "Error", message: error?.localizedDescription ?? "Image saved successfully", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
