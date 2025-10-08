//
//  MergeImagesViewController.swift
//  ImageTool
//
//  Created by Vishal Kamble on 07/10/25.
//

import UIKit

class MergeImagesViewController: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate {

    private var scrollView = UIScrollView()
    private var stackView = UIStackView()
    
    private var pickButton = UIButton(type: .system)
    private var saveButton = UIButton(type: .system)
    private var modeSegment = UISegmentedControl(items: ["Horizontal", "Vertical"])
    
    private var images: [UIImage] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupUI()
    }

    private func setupUI() {
        // ScrollView + StackView
        scrollView.alwaysBounceVertical = true
        scrollView.backgroundColor = .secondarySystemBackground
        view.addSubview(scrollView)
        scrollView.translatesAutoresizingMaskIntoConstraints = false

        stackView.axis = .horizontal
        stackView.spacing = 8
        stackView.alignment = .center
        scrollView.addSubview(stackView)
        stackView.translatesAutoresizingMaskIntoConstraints = false

        // Buttons
        pickButton.setTitle("Pick Images", for: .normal)
        pickButton.addTarget(self, action: #selector(pickImages), for: .touchUpInside)
        view.addSubview(pickButton)
        pickButton.translatesAutoresizingMaskIntoConstraints = false

        saveButton.setTitle("Save Merged Image", for: .normal)
        saveButton.addTarget(self, action: #selector(saveMergedImage), for: .touchUpInside)
        view.addSubview(saveButton)
        saveButton.translatesAutoresizingMaskIntoConstraints = false

        // Merge Mode
        modeSegment.selectedSegmentIndex = 0
        view.addSubview(modeSegment)
        modeSegment.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            scrollView.heightAnchor.constraint(equalTo: view.heightAnchor, multiplier: 0.5),

            stackView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            stackView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            stackView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            stackView.heightAnchor.constraint(equalTo: scrollView.heightAnchor),

            pickButton.topAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: 16),
            pickButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            modeSegment.topAnchor.constraint(equalTo: pickButton.bottomAnchor, constant: 16),
            modeSegment.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            modeSegment.widthAnchor.constraint(equalToConstant: 200),

            saveButton.topAnchor.constraint(equalTo: modeSegment.bottomAnchor, constant: 16),
            saveButton.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }

    @objc private func pickImages() {
        let picker = UIImagePickerController()
        picker.delegate = self
        picker.sourceType = .photoLibrary
        picker.allowsEditing = false
        picker.modalPresentationStyle = .fullScreen
        present(picker, animated: true)
    }

    // Single image at a time for simplicity
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        picker.dismiss(animated: true)
        if let img = info[.originalImage] as? UIImage {
            images.append(img)
            addImagePreview(img)
        }
    }

    private func addImagePreview(_ image: UIImage) {
        let imgView = UIImageView(image: image)
        imgView.contentMode = .scaleAspectFit
        imgView.clipsToBounds = true
        imgView.layer.borderWidth = 1
        imgView.layer.borderColor = UIColor.systemGray4.cgColor
        imgView.translatesAutoresizingMaskIntoConstraints = false
        imgView.widthAnchor.constraint(equalToConstant: 100).isActive = true
        imgView.heightAnchor.constraint(equalToConstant: 100).isActive = true
        stackView.addArrangedSubview(imgView)
    }

    @objc private func saveMergedImage() {
        guard !images.isEmpty else { return }

        let isHorizontal = modeSegment.selectedSegmentIndex == 0
        var totalWidth: CGFloat = 0
        var totalHeight: CGFloat = 0

        if isHorizontal {
            totalWidth = images.reduce(0) { $0 + $1.size.width }
            totalHeight = images.map { $0.size.height }.max() ?? 0
        } else {
            totalHeight = images.reduce(0) { $0 + $1.size.height }
            totalWidth = images.map { $0.size.width }.max() ?? 0
        }

        UIGraphicsBeginImageContextWithOptions(CGSize(width: totalWidth, height: totalHeight), false, 0)

        var xOffset: CGFloat = 0
        var yOffset: CGFloat = 0
        for img in images {
            img.draw(at: CGPoint(x: xOffset, y: yOffset))
            if isHorizontal {
                xOffset += img.size.width
            } else {
                yOffset += img.size.height
            }
        }

        let mergedImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()

        if let mergedImage = mergedImage {
            UIImageWriteToSavedPhotosAlbum(mergedImage, self, #selector(saved(_:didFinishSavingWithError:contextInfo:)), nil)
        }
    }

    @objc private func saved(_ image: UIImage, didFinishSavingWithError error: Error?, contextInfo: UnsafeRawPointer) {
        let alert = UIAlertController(title: error == nil ? "Saved" : "Error", message: error?.localizedDescription ?? "Merged image saved successfully", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
