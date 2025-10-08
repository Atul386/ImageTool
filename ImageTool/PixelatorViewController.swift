//
//  PixelatorViewController.swift
//  ImageTool
//
//  Created by Vishal Kamble on 07/10/25.
//

import UIKit

class PixelatorViewController: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate {

    private var imageView = UIImageView()
    private var pickButton = UIButton(type: .system)
    private var saveButton = UIButton(type: .system)
    private var slider = UISlider()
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

        saveButton.setTitle("Save Pixelated", for: .normal)
        saveButton.addTarget(self, action: #selector(saveImage), for: .touchUpInside)
        view.addSubview(saveButton)
        saveButton.translatesAutoresizingMaskIntoConstraints = false

        slider.minimumValue = 1
        slider.maximumValue = 50
        slider.value = 10
        slider.addTarget(self, action: #selector(applyPixelation), for: .valueChanged)
        view.addSubview(slider)
        slider.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            imageView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            imageView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            imageView.heightAnchor.constraint(equalTo: view.heightAnchor, multiplier: 0.5),

            slider.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 16),
            slider.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            slider.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),

            pickButton.topAnchor.constraint(equalTo: slider.bottomAnchor, constant: 16),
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
            imageView.image = img
        }
    }

    @objc private func applyPixelation() {
        guard let img = currentImage else { return }
        let scale = Int(slider.value)
        UIGraphicsBeginImageContextWithOptions(img.size, false, 0)
        let context = UIGraphicsGetCurrentContext()!
        let width = Int(img.size.width)
        let height = Int(img.size.height)
        for y in stride(from: 0, to: height, by: scale) {
            for x in stride(from: 0, to: width, by: scale) {
                let rect = CGRect(x: x, y: y, width: scale, height: scale)
                if let cg = img.cgImage?.cropping(to: rect) {
                    let color = UIColor(patternImage: UIImage(cgImage: cg))
                    context.setFillColor(color.cgColor)
                    context.fill(rect)
                }
            }
        }
        let pixelated = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        imageView.image = pixelated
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
