import UIKit
import Kingfisher

extension UIImageView {
    /// Load ảnh remote qua Kingfisher (cache disk+memory), placeholder khi tải/lỗi.
    func setImage(url: String?, placeholder: UIImage? = nil) {
        guard let urlString = url, let u = URL(string: urlString) else {
            image = placeholder
            return
        }
        kf.setImage(with: u, placeholder: placeholder)
    }
}
