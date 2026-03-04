//
//  RequestAuthView.swift
//  SitUpSis
//
//  Created by Daniyar Kurmanbayev on 2023-06-24.
//

import Foundation
import UIKit
import SnapKit

final class RequestAuthView: SLView {
    private(set) lazy var iconContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = SLColors.accent3.getColor()
        view.layer.cornerRadius = 24
        view.layer.cornerCurve = .continuous
        return view
    }()

    private(set) lazy var iconView: UIImageView = {
        let view = UIImageView(image: UIImage(systemName: "checkmark.shield.fill"))
        view.tintColor = SLColors.accent1.getColor()
        view.contentMode = .scaleAspectFit
        return view
    }()

    private(set) lazy var cardView: UIView = {
        let view = UIView()
        view.backgroundColor = SLColors.backgroundElevated.getColor()
        view.layer.cornerRadius = 22
        view.layer.cornerCurve = .continuous
        view.layer.borderWidth = 1
        view.layer.borderColor = SLColors.gray3.getColor()?.cgColor
        view.layer.shadowColor = UIColor.black.withAlphaComponent(0.1).cgColor
        view.layer.shadowRadius = 12
        view.layer.shadowOffset = CGSize(width: 0, height: 6)
        view.layer.shadowOpacity = 1
        return view
    }()

    private(set) lazy var titleLabel: UILabel = {
        let view = UILabel()
        view.font = SLFonts.primary.getFont(ofSize: 26, weight: .bold)
        view.textColor = SLColors.label1.getColor()
        view.text = SLTexts.RequestAuth.title.localized()
        view.textAlignment = .center
        view.numberOfLines = 0
        return view
    }()
    
    private(set) lazy var subtitleLabel: UILabel = {
        let view = UILabel()
        view.font = SLFonts.primary.getFont(ofSize: 14, weight: .regular)
        view.textColor = SLColors.label2.getColor()
        view.text = SLTexts.RequestAuth.subtitle.localized()
        view.textAlignment = .center
        view.numberOfLines = 0
        return view
    }()
    
    private(set) lazy var button: UIButton = {
        let view = UIButton()
        view.setImage(SLImages.RequestAuth.alert.getImage(), for: .normal)
        view.imageView?.contentMode = .scaleAspectFit
        view.adjustsImageWhenHighlighted = false
        view.backgroundColor = SLColors.background2.getColor()
        view.layer.cornerRadius = 16
        view.layer.cornerCurve = .continuous
        view.layer.masksToBounds = true
        view.layer.borderWidth = 1
        view.layer.borderColor = SLColors.gray3.getColor()?.cgColor
        return view
    }()
    
    private(set) lazy var cardStackView: UIStackView = {
        let view = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel, button])
        view.axis = .vertical
        view.distribution = .fill
        view.alignment = .fill
        view.spacing = 14
        view.setCustomSpacing(20, after: subtitleLabel)
        return view
    }()
    
    private(set) lazy var footnoteLabel: UILabel = {
        let view = UILabel()
        view.font = SLFonts.primary.getFont(ofSize: 12, weight: .regular)
        view.textColor = SLColors.gray1.getColor()
        view.text = SLTexts.RequestAuth.footnote.localized()
        view.textAlignment = .center
        view.numberOfLines = 0
        view.backgroundColor = SLColors.background2.getColor()
        view.layer.cornerRadius = 12
        view.layer.cornerCurve = .continuous
        view.layer.masksToBounds = true
        return view
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        layoutUI()
    }
    
    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func layoutUI() {
        [iconContainerView, cardView, footnoteLabel].forEach(addSubview(_:))
        iconContainerView.addSubview(iconView)
        cardView.addSubview(cardStackView)

        iconContainerView.snp.makeConstraints({
            $0.top.equalToSuperview().offset(12)
            $0.centerX.equalToSuperview()
            $0.size.equalTo(48)
        })

        iconView.snp.makeConstraints({
            $0.center.equalToSuperview()
            $0.size.equalTo(24)
        })

        cardView.snp.makeConstraints({
            $0.top.equalTo(iconContainerView.snp.bottom).offset(14)
            $0.centerY.equalToSuperview().offset(-10).priority(.high)
            $0.horizontalEdges.equalToSuperview()
            $0.bottom.lessThanOrEqualTo(footnoteLabel.snp.top).offset(-16)
        })

        cardStackView.snp.makeConstraints({
            $0.edges.equalToSuperview().inset(16)
        })

        button.snp.makeConstraints({
            $0.height.equalTo(200)
        })
        
        footnoteLabel.snp.makeConstraints({
            $0.bottom.equalToSuperview().inset(4)
            $0.horizontalEdges.equalToSuperview().inset(4)
            $0.height.greaterThanOrEqualTo(44)
        })
    }
}
