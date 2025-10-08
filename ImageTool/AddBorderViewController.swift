//
//  AddBorderViewController.swift
//  ImageTool
//
//  Created by Vishal Kamble on 07/10/25.
//

import UIKit

@available(iOS 14.0, *)
class AddBorderViewController: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate {

    private var imageView = UIImageView()
    private var pickButton = UIButton(type: .system)
    private var saveButton = UIButton(type: .system)
    
    private var borderWidthSlider = UISlider()
    private var cornerRadiusSlider = UISlider()
    private var colorButton = UIButton(type: .system)
    
    private var currentImage: UIImage?
    private var borderColor: UIColor = .black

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

        saveButton.setTitle("Save Image", for: .normal)
        saveButton.addTarget(self, action: #selector(saveImage), for: .touchUpInside)
        view.addSubview(saveButton)
        saveButton.translatesAutoresizingMaskIntoConstraints = false

        borderWidthSlider.minimumValue = 0
        borderWidthSlider.maximumValue = 50
        borderWidthSlider.value = 5
        borderWidthSlider.addTarget(self, action: #selector(updateBorder), for: .valueChanged)
        view.addSubview(borderWidthSlider)
        borderWidthSlider.translatesAutoresizingMaskIntoConstraints = false

        cornerRadiusSlider.minimumValue = 0
        cornerRadiusSlider.maximumValue = 50
        cornerRadiusSlider.value = 0
        cornerRadiusSlider.addTarget(self, action: #selector(updateBorder), for: .valueChanged)
        view.addSubview(cornerRadiusSlider)
        cornerRadiusSlider.translatesAutoresizingMaskIntoConstraints = false

        colorButton.setTitle("Pick Color", for: .normal)
        colorButton.addTarget(self, action: #selector(pickColor), for: .touchUpInside)
        view.addSubview(colorButton)
        colorButton.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            imageView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            imageView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            imageView.heightAnchor.constraint(equalTo: view.heightAnchor, multiplier: 0.5),

            pickButton.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 16),
            pickButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            borderWidthSlider.topAnchor.constraint(equalTo: pickButton.bottomAnchor, constant: 16),
            borderWidthSlider.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            borderWidthSlider.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),

            cornerRadiusSlider.topAnchor.constraint(equalTo: borderWidthSlider.bottomAnchor, constant: 16),
            cornerRadiusSlider.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            cornerRadiusSlider.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),

            colorButton.topAnchor.constraint(equalTo: cornerRadiusSlider.bottomAnchor, constant: 16),
            colorButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            saveButton.topAnchor.constraint(equalTo: colorButton.bottomAnchor, constant: 16),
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
            updateBorder()
        }
    }

    @objc private func updateBorder() {
        guard imageView.image != nil else { return }
        imageView.layer.borderWidth = CGFloat(borderWidthSlider.value)
        imageView.layer.cornerRadius = CGFloat(cornerRadiusSlider.value)
        imageView.layer.borderColor = borderColor.cgColor
        imageView.clipsToBounds = true
    }

    @available(iOS 14.0, *)
    @objc private func pickColor() {
        let colorPicker = UIColorPickerViewController()
        colorPicker.delegate = self
        colorPicker.selectedColor = borderColor
        present(colorPicker, animated: true)
    }

    @objc private func saveImage() {
        guard let img = imageView.image else { return }

        UIGraphicsBeginImageContextWithOptions(img.size, false, img.scale)
        let context = UIGraphicsGetCurrentContext()!
        let rect = CGRect(origin: .zero, size: img.size)

        // Draw original image
        img.draw(in: rect)

        // Draw border
        let borderWidth = CGFloat(borderWidthSlider.value)
        context.setStrokeColor(borderColor.cgColor)
        context.setLineWidth(borderWidth)
        let borderRect = rect.insetBy(dx: borderWidth/2, dy: borderWidth/2)
        context.stroke(borderRect)

        let finalImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()

        if let finalImage = finalImage {
            UIImageWriteToSavedPhotosAlbum(finalImage, self, #selector(saved(_:didFinishSavingWithError:contextInfo:)), nil)
        }
    }

    @objc private func saved(_ image: UIImage, didFinishSavingWithError error: Error?, contextInfo: UnsafeRawPointer) {
        let alert = UIAlertController(title: error == nil ? "Saved" : "Error", message: error?.localizedDescription ?? "Image saved successfully", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

@available(iOS 14.0, *)
extension AddBorderViewController: UIColorPickerViewControllerDelegate {
    func colorPickerViewControllerDidSelectColor(_ viewController: UIColorPickerViewController) {
        borderColor = viewController.selectedColor
        updateBorder()
    }
}
