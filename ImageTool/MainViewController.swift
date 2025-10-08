//
//  ViewController.swift
//  ImageTool
//
//  Created by Vishal Kamble on 06/10/25.
//

import UIKit

class MainViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Image Tools"
        view.backgroundColor = .systemBackground
        setupUI()
    }

    private func setupUI() {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 16
        stack.alignment = .fill
        stack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor, constant: -20),
            stack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor)
        ])

        // ✅ Properly typed tuple array
        let tools: [(String, UIViewController.Type)] = [
            ("🗜️ Image Compressor", CompressorViewController.self),
            ("💧 Add Watermark", WatermarkViewController.self),
            ("🎨 Invert Colors", ColorInverterViewController.self),
            ("🟣 Pixelator", PixelatorViewController.self),
            ("🧬 Image → Base64", Base64ConverterViewController.self),
            ("✂️ Crop & Resize", CropResizeViewController.self),
            ("🧼 Trim Transparent Pixels", TrimTransparentViewController.self),
            ("🖼️ Add Borders", AddBorderViewController.self),
            ("➕ Merge Images", MergeImagesViewController.self)
        ]

        for (title, vcType) in tools {
            let button = createToolButton(title: title)
            button.addAction(UIAction { [weak self] _ in
                let vc = vcType.init()
                vc.title = title
                self?.navigationController?.pushViewController(vc, animated: true)
            }, for: .touchUpInside)
            stack.addArrangedSubview(button)
        }
    }

    private func createToolButton(title: String) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = UIFont.boldSystemFont(ofSize: 18)
        button.backgroundColor = .systemBlue
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 12
        button.heightAnchor.constraint(equalToConstant: 55).isActive = true
        return button
    }
}



