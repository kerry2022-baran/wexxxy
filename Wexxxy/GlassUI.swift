import UIKit

enum WexxxyStyle {
    static let ink = UIColor(white: 0.08, alpha: 1)
    static let text = UIColor(white: 0.10, alpha: 1)
    static let muted = UIColor(white: 0.38, alpha: 1)
    static let white = UIColor(white: 0.98, alpha: 1)
    static let font = UIFont.systemFont(ofSize: 16, weight: .regular)
    static let bold = UIFont.systemFont(ofSize: 17, weight: .bold)
}

final class GlassCardView: UIView {
    let contentView = UIView()
    private let blur = UIVisualEffectView(effect: UIBlurEffect(style: .extraLight))
    init(cornerRadius: CGFloat = 22) {
        super.init(frame: .zero)
        layer.cornerRadius = cornerRadius
        layer.masksToBounds = false
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.18
        layer.shadowRadius = 18
        layer.shadowOffset = CGSize(width: 0, height: 9)
        blur.translatesAutoresizingMaskIntoConstraints = false
        blur.layer.cornerRadius = cornerRadius
        blur.clipsToBounds = true
        addSubview(blur)
        contentView.translatesAutoresizingMaskIntoConstraints = false
        blur.contentView.addSubview(contentView)
        NSLayoutConstraint.activate([
            blur.leadingAnchor.constraint(equalTo: leadingAnchor), blur.trailingAnchor.constraint(equalTo: trailingAnchor),
            blur.topAnchor.constraint(equalTo: topAnchor), blur.bottomAnchor.constraint(equalTo: bottomAnchor),
            contentView.leadingAnchor.constraint(equalTo: blur.contentView.leadingAnchor), contentView.trailingAnchor.constraint(equalTo: blur.contentView.trailingAnchor),
            contentView.topAnchor.constraint(equalTo: blur.contentView.topAnchor), contentView.bottomAnchor.constraint(equalTo: blur.contentView.bottomAnchor)
        ])
        layer.borderWidth = 1
        layer.borderColor = UIColor.white.withAlphaComponent(0.75).cgColor
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}

final class IconView: UIView {
    enum Kind { case microphone, search, wifi, bluetooth, airplane, accessibility, general, vpn, plus, chevron }
    var kind: Kind = .microphone { didSet { setNeedsDisplay() } }
    var tint = UIColor(white: 0.18, alpha: 1) { didSet { setNeedsDisplay() } }
    init(_ kind: Kind, size: CGFloat = 22) {
        self.kind = kind
        super.init(frame: CGRect(x: 0, y: 0, width: size, height: size))
        backgroundColor = .clear
        isOpaque = false
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }
        context.setStrokeColor(tint.cgColor); context.setFillColor(tint.cgColor); context.setLineWidth(max(1.7, rect.width * 0.085)); context.setLineCap(.round); context.setLineJoin(.round)
        let w = rect.width, h = rect.height
        func line(_ points: [CGPoint]) { guard let first = points.first else { return }; context.beginPath(); context.move(to: first); for p in points.dropFirst() { context.addLine(to: p) }; context.strokePath() }
        switch kind {
        case .microphone:
            let capsule = CGRect(x: w*0.38, y: h*0.12, width: w*0.24, height: h*0.48)
            context.addPath(UIBezierPath(roundedRect: capsule, cornerRadius: w*0.12).cgPath); context.strokePath()
            context.beginPath(); context.addArc(center: CGPoint(x:w/2,y:h*0.53), radius:w*0.29, startAngle:CGFloat.pi, endAngle:0, clockwise:false); context.strokePath()
            line([CGPoint(x:w/2,y:h*0.82),CGPoint(x:w/2,y:h*0.68)]); line([CGPoint(x:w*0.34,y:h*0.84),CGPoint(x:w*0.66,y:h*0.84)])
        case .search:
            context.strokeEllipse(in: CGRect(x:w*0.12,y:h*0.10,width:w*0.55,height:h*0.55)); line([CGPoint(x:w*0.58,y:h*0.58),CGPoint(x:w*0.88,y:h*0.88)])
        case .wifi:
            for scale in [CGFloat(0.78), CGFloat(0.52), CGFloat(0.25)] { context.beginPath(); context.addArc(center: CGPoint(x:w/2,y:h*0.77), radius:w*scale*0.52, startAngle:CGFloat.pi*1.17, endAngle:CGFloat.pi*1.83, clockwise:false); context.strokePath() }; context.fillEllipse(in:CGRect(x:w*0.44,y:h*0.76,width:w*0.12,height:w*0.12))
        case .bluetooth:
            line([CGPoint(x:w*0.48,y:h*0.08),CGPoint(x:w*0.48,y:h*0.92),CGPoint(x:w*0.78,y:h*0.68),CGPoint(x:w*0.25,y:h*0.29),CGPoint(x:w*0.48,y:h*0.08),CGPoint(x:w*0.78,y:h*0.32),CGPoint(x:w*0.25,y:h*0.71),CGPoint(x:w*0.48,y:h*0.92)])
        case .airplane:
            line([CGPoint(x:w*0.48,y:h*0.08),CGPoint(x:w*0.58,y:h*0.48),CGPoint(x:w*0.88,y:h*0.65),CGPoint(x:w*0.88,y:h*0.75),CGPoint(x:w*0.56,y:h*0.67),CGPoint(x:w*0.56,y:h*0.88),CGPoint(x:w*0.70,y:h*0.98),CGPoint(x:w*0.70,y:h*1.03),CGPoint(x:w*0.48,y:h*0.96),CGPoint(x:w*0.26,y:h*1.03),CGPoint(x:w*0.26,y:h*0.98),CGPoint(x:w*0.40,y:h*0.88),CGPoint(x:w*0.40,y:h*0.67),CGPoint(x:w*0.12,y:h*0.75),CGPoint(x:w*0.12,y:h*0.65),CGPoint(x:w*0.42,y:h*0.48),CGPoint(x:w*0.48,y:h*0.08)])
        case .accessibility:
            context.strokeEllipse(in:CGRect(x:w*0.40,y:h*0.08,width:w*0.20,height:h*0.20)); line([CGPoint(x:w*0.16,y:h*0.40),CGPoint(x:w*0.84,y:h*0.40)]); line([CGPoint(x:w*0.50,y:h*0.41),CGPoint(x:w*0.50,y:h*0.62),CGPoint(x:w*0.32,y:h*0.89)]); line([CGPoint(x:w*0.50,y:h*0.62),CGPoint(x:w*0.68,y:h*0.89)])
        case .general:
            context.strokeEllipse(in:CGRect(x:w*0.13,y:h*0.13,width:w*0.74,height:h*0.74)); context.strokeEllipse(in:CGRect(x:w*0.34,y:h*0.34,width:w*0.32,height:h*0.32))
        case .vpn:
            context.addPath(UIBezierPath(roundedRect:CGRect(x:w*0.20,y:h*0.40,width:w*0.60,height:h*0.45),cornerRadius:4).cgPath); context.strokePath(); context.beginPath(); context.addArc(center:CGPoint(x:w/2,y:h*0.41),radius:w*0.20,startAngle:CGFloat.pi,endAngle:0,clockwise:false); context.strokePath()
        case .plus:
            line([CGPoint(x:w*0.5,y:h*0.18),CGPoint(x:w*0.5,y:h*0.82)]); line([CGPoint(x:w*0.18,y:h*0.5),CGPoint(x:w*0.82,y:h*0.5)])
        case .chevron:
            line([CGPoint(x:w*0.38,y:h*0.18),CGPoint(x:w*0.68,y:h*0.5),CGPoint(x:w*0.38,y:h*0.82)])
        }
    }
}

extension UIView {
    func pinEdges(to view: UIView, insets: UIEdgeInsets = .zero) {
        translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([leadingAnchor.constraint(equalTo:view.leadingAnchor,constant:insets.left), trailingAnchor.constraint(equalTo:view.trailingAnchor,constant:-insets.right), topAnchor.constraint(equalTo:view.topAnchor,constant:insets.top), bottomAnchor.constraint(equalTo:view.bottomAnchor,constant:-insets.bottom)])
    }
}

func makeTextLabel(_ text: String, size: CGFloat = 16, weight: UIFont.Weight = .regular, color: UIColor = WexxxyStyle.text) -> UILabel {
    let label = UILabel(); label.text = text; label.font = UIFont.systemFont(ofSize: size, weight: weight); label.textColor = color; label.numberOfLines = 0; return label
}
