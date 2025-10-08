//
//  CropResizeViewController.swift
//  ImageTool
//
//  Created by Vishal Kamble on 07/10/25.
//

import UIKit

class CropResizeViewController: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate {

    private var imageView = UIImageView()
    private var pickButton = UIButton(type: .system)
    private var saveButton = UIButton(type: .system)
    private var cropButton = UIButton(type: .system)
    private var currentImage: UIImage?
    private var cropRect: CGRect = .zero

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
        imageView.isUserInteractionEnabled = true
        view.addSubview(imageView)
        imageView.translatesAutoresizingMaskIntoConstraints = false

        pickButton.setTitle("Pick Image", for: .normal)
        pickButton.addTarget(self, action: #selector(pickImage), for: .touchUpInside)
        view.addSubview(pickButton)
        pickButton.translatesAutoresizingMaskIntoConstraints = false

        cropButton.setTitle("Crop Center", for: .normal)
        cropButton.addTarget(self, action: #selector(cropImage), for: .touchUpInside)
        view.addSubview(cropButton)
        cropButton.translatesAutoresizingMaskIntoConstraints = false

        saveButton.setTitle("Save Cropped", for: .normal)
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

            cropButton.topAnchor.constraint(equalTo: pickButton.bottomAnchor, constant: 16),
            cropButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            saveButton.topAnchor.constraint(equalTo: cropButton.bottomAnchor, constant: 16),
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

    @objc private func cropImage() {
        guard let img = currentImage else { return }
        let size = min(img.size.width, img.size.height)
        let x = (img.size.width - size) / 2
        let y = (img.size.height - size) / 2
        let rect = CGRect(x: x, y: y, width: size, height: size)
        if let cg = img.cgImage?.cropping(to: rect) {
            let cropped = UIImage(cgImage: cg)
            imageView.image = cropped
            currentImage = cropped
        }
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
