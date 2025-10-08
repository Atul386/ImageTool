//
//  AppTabBarController.swift
//  ImageTool
//
//  Created by Vishal Kamble on 07/10/25.
//

import UIKit

class AppTabBarController: UITabBarController {

    override func viewDidLoad() {
        super.viewDidLoad()
        
        let compressorVC = CompressorViewController()
        compressorVC.title = "Compress"
        compressorVC.tabBarItem = UITabBarItem(title: "Compress", image: UIImage(systemName: "arrow.down.to.line.alt"), tag: 0)
        
        let watermarkVC = WatermarkViewController()
        watermarkVC.title = "Watermark"
        watermarkVC.tabBarItem = UITabBarItem(title: "Watermark", image: UIImage(systemName: "drop.fill"), tag: 1)
        
        let cropperVC = CropResizeViewController()
        cropperVC.title = "Crop & Resize"
        cropperVC.tabBarItem = UITabBarItem(title: "Crop/Resize", image: UIImage(systemName: "crop"), tag: 2)
        
        let pixelatorVC = PixelatorViewController()
        pixelatorVC.title = "Pixelate"
        pixelatorVC.tabBarItem = UITabBarItem(title: "Pixelate", image: UIImage(systemName: "circle.grid.3x3.fill"), tag: 3)
        
        let inverterVC = ColorInverterViewController()
        inverterVC.title = "Invert Colors"
        inverterVC.tabBarItem = UITabBarItem(title: "Invert", image: UIImage(systemName: "circle.lefthalf.fill"), tag: 4)
        
        let mergeVC = MergeImagesViewController()
        mergeVC.title = "Merge Images"
        mergeVC.tabBarItem = UITabBarItem(title: "Merge", image: UIImage(systemName: "rectangle.stack.fill"), tag: 5)
        
        let base64VC = Base64ConverterViewController()
        base64VC.title = "Base64"
        base64VC.tabBarItem = UITabBarItem(title: "Base64", image: UIImage(systemName: "doc.on.doc.fill"), tag: 6)
        
        viewControllers = [
            UINavigationController(rootViewController: compressorVC),
            UINavigationController(rootViewController: watermarkVC),
            UINavigationController(rootViewController: cropperVC),
            UINavigationController(rootViewController: pixelatorVC),
            UINavigationController(rootViewController: inverterVC),
            UINavigationController(rootViewController: mergeVC),
            UINavigationController(rootViewController: base64VC)
        ]
        
        tabBar.tintColor = .systemBlue
        tabBar.backgroundColor = .systemBackground
    }
}

