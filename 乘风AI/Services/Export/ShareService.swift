import Foundation
import UIKit
import SwiftUI

class ShareService {
    func share(text: String, from viewController: UIViewController) {
        let activityViewController = UIActivityViewController(activityItems: [text], applicationActivities: nil)
        activityViewController.popoverPresentationController?.sourceView = viewController.view
        
        if let popover = activityViewController.popoverPresentationController {
            popover.sourceRect = viewController.view.bounds
        }
        
        viewController.present(activityViewController, animated: true, completion: nil)
    }
    
    func shareFile(at url: URL, from viewController: UIViewController) {
        let activityViewController = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        activityViewController.popoverPresentationController?.sourceView = viewController.view
        
        if let popover = activityViewController.popoverPresentationController {
            popover.sourceRect = viewController.view.bounds
        }
        
        viewController.present(activityViewController, animated: true, completion: nil)
    }
    
    func shareFiles(at urls: [URL], from viewController: UIViewController) {
        let activityViewController = UIActivityViewController(activityItems: urls, applicationActivities: nil)
        activityViewController.popoverPresentationController?.sourceView = viewController.view
        
        if let popover = activityViewController.popoverPresentationController {
            popover.sourceRect = viewController.view.bounds
        }
        
        viewController.present(activityViewController, animated: true, completion: nil)
    }
}

struct ActivityView: UIViewControllerRepresentable {
    let activityItems: [Any]
    let applicationActivities: [UIActivity]?
    
    func makeUIViewController(context: UIViewControllerRepresentableContext<ActivityView>) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: activityItems, applicationActivities: applicationActivities)
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: UIViewControllerRepresentableContext<ActivityView>) {}
}
