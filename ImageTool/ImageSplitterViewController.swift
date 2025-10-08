//
//  ImageSplitterViewController.swift
//  ImageTool
//
//  Created by Vishal Kamble on 06/10/25.
//

import UIKit

class ImageSplitterViewController: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate, UITextFieldDelegate {
    
    private let imageView = UIImageView()
    private let topImageView = UIImageView()
    private let bottomImageView = UIImageView()
    private let dividerView = UIView()
    private let modeSegment = UISegmentedControl(items: ["Vertical", "Horizontal"])
    private let measurementField = UITextField()
    private let pickButton = UIButton(type: .system)
    private let saveButton = UIButton(type: .system)
    private let controlsStack = UIStackView()
    private let previewStack = UIStackView()
    
    
    var currentImage: UIImage?
    private var isVertical = true
    private var dividerPosition: CGFloat = 0.5

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupUI()
    }

    private func setupUI() {
        // Image Picker / Main Image
        imageView.contentMode = .scaleAspectFit
        imageView.backgroundColor = .secondarySystemBackground
        imageView.isUserInteractionEnabled = true
        imageView.layer.borderWidth = 1
        imageView.layer.borderColor = UIColor.systemGray4.cgColor
        view.addSubview(imageView)
        imageView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            imageView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            imageView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            imageView.heightAnchor.constraint(equalTo: view.heightAnchor, multiplier: 0.35)
        ])
        
        // Divider
        dividerView.backgroundColor = .systemBlue
        dividerView.layer.cornerRadius = 2
        imageView.addSubview(dividerView)
        let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        dividerView.addGestureRecognizer(pan)
        
        // Controls Stack
        controlsStack.axis = .horizontal
        controlsStack.spacing = 10
        controlsStack.distribution = .fillEqually
        view.addSubview(controlsStack)
        controlsStack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            controlsStack.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 16),
            controlsStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            controlsStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            controlsStack.heightAnchor.constraint(equalToConstant: 40)
        ])
        
        modeSegment.selectedSegmentIndex = 0
        modeSegment.addTarget(self, action: #selector(modeChanged), for: .valueChanged)
        controlsStack.addArrangedSubview(modeSegment)
        
        measurementField.placeholder = "px or % (e.g. 200 or 40%)"
        measurementField.borderStyle = .roundedRect
        measurementField.delegate = self
        controlsStack.addArrangedSubview(measurementField)
        
        pickButton.setTitle("Pick Image", for: .normal)
        pickButton.addTarget(self, action: #selector(pickImage), for: .touchUpInside)
        controlsStack.addArrangedSubview(pickButton)
        
        saveButton.setTitle("Save Split", for: .normal)
        saveButton.addTarget(self, action: #selector(saveSplitImages), for: .touchUpInside)
        controlsStack.addArrangedSubview(saveButton)
        
        // Preview Stack
        previewStack.axis = .horizontal
        previewStack.distribution = .fillEqually
        previewStack.spacing = 8
        view.addSubview(previewStack)
        previewStack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            previewStack.topAnchor.constraint(equalTo: controlsStack.bottomAnchor, constant: 16),
            previewStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            previewStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            previewStack.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16)
        ])
        
        [topImageView, bottomImageView].forEach {
            $0.contentMode = .scaleAspectFit
            $0.backgroundColor = .tertiarySystemBackground
            $0.layer.borderWidth = 1
            $0.layer.borderColor = UIColor.systemGray4.cgColor
            previewStack.addArrangedSubview($0)
        }
        
        updateDivider()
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
            updateDivider()
            splitImage()
        }
    }

    @objc private func modeChanged() {
        isVertical = modeSegment.selectedSegmentIndex == 0
        updateDivider()
        splitImage()
    }

    private func updateDivider() {
        guard imageView.image != nil else { return }
        let frame = imageView.bounds
        if isVertical {
            dividerView.frame = CGRect(x: frame.width * dividerPosition - 2, y: 0, width: 4, height: frame.height)
        } else {
            dividerView.frame = CGRect(x: 0, y: frame.height * dividerPosition - 2, width: frame.width, height: 4)
        }
    }

    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        guard imageView.image != nil else { return }
        let translation = gesture.translation(in: imageView)
        var newPosition = dividerPosition
        if isVertical {
            newPosition = (dividerView.center.x + translation.x) / imageView.bounds.width
        } else {
            newPosition = (dividerView.center.y + translation.y) / imageView.bounds.height
        }
        dividerPosition = min(max(newPosition, 0.1), 0.9)
        updateDivider()
        gesture.setTranslation(.zero, in: imageView)
        splitImage()
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        applyMeasurement()
        return true
    }

    private func applyMeasurement() {
        guard let text = measurementField.text, imageView.image != nil else { return }
        let frame = imageView.bounds
        if text.contains("%"), let percent = Double(text.replacingOccurrences(of: "%", with: "")) {
            dividerPosition = CGFloat(percent / 100)
        } else if let pixels = Double(text) {
            dividerPosition = isVertical ? CGFloat(pixels)/frame.width : CGFloat(pixels)/frame.height
        }
        dividerPosition = min(max(dividerPosition, 0.1), 0.9)
        updateDivider()
        splitImage()
    }

    private func splitImage() {
        guard let img = currentImage, let cgImage = img.cgImage else { return }
        var firstRect: CGRect
        var secondRect: CGRect
        if isVertical {
            let splitX = img.size.width * dividerPosition
            firstRect = CGRect(x: 0, y: 0, width: splitX, height: img.size.height)
            secondRect = CGRect(x: splitX, y: 0, width: img.size.width - splitX, height: img.size.height)
        } else {
            let splitY = img.size.height * dividerPosition
            firstRect = CGRect(x: 0, y: 0, width: img.size.width, height: splitY)
            secondRect = CGRect(x: 0, y: splitY, width: img.size.width, height: img.size.height - splitY)
        }
        if let firstCG = cgImage.cropping(to: firstRect), let secondCG = cgImage.cropping(to: secondRect) {
            topImageView.image = UIImage(cgImage: firstCG)
            bottomImageView.image = UIImage(cgImage: secondCG)
        }
    }

    @objc private func saveSplitImages() {
        guard let topImg = topImageView.image, let bottomImg = bottomImageView.image else { return }
        UIImageWriteToSavedPhotosAlbum(topImg, self, #selector(imageSaved(_:didFinishSavingWithError:contextInfo:)), nil)
        UIImageWriteToSavedPhotosAlbum(bottomImg, self, #selector(imageSaved(_:didFinishSavingWithError:contextInfo:)), nil)
    }

    @objc private func imageSaved(_ image: UIImage, didFinishSavingWithError error: Error?, contextInfo: UnsafeRawPointer) {
        let alert = UIAlertController(title: error == nil ? "Saved" : "Error", message: error?.localizedDescription ?? "Image saved successfully", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

