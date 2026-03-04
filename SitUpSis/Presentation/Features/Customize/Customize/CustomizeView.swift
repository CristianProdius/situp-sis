//
//  CustomizeView.swift
//  SitUpSis
//
//  Created by Daniyar Kurmanbayev on 2023-12-04.
//

import Foundation
import UIKit
import SnapKit

final class CustomizeView: SLBaseView {
    private enum Layout {
        static let containerHorizontalInset: CGFloat = 20
        static let containerTopSpacing: CGFloat = 12
        static let cardInnerInset: CGFloat = 16
        static let iconSize: CGFloat = 34
        static let iconToTitleSpacing: CGFloat = 12
        static let titleToMetaSpacing: CGFloat = 12
        static let metaToStatusSpacing: CGFloat = 10
        static let statusToButtonSpacing: CGFloat = 14
        static let settingsTopSpacing: CGFloat = 14
    }

    private(set) lazy var challengeIconView: UIImageView = {
        let imageView = UIImageView(image: UIImage(systemName: "figure.core.training"))
        imageView.tintColor = SLColors.accent1.getColor()
        imageView.contentMode = .scaleAspectFit
        imageView.backgroundColor = SLColors.background2.getColor()
        imageView.layer.cornerRadius = 16
        imageView.layer.cornerCurve = .continuous
        return imageView
    }()

    private(set) lazy var challengeContainer: UIView = {
        let view = UIView()
        view.backgroundColor = SLColors.backgroundElevated.getColor()
        view.layer.cornerRadius = 20
        view.layer.cornerCurve = .continuous
        view.layer.borderWidth = 1
        view.layer.borderColor = SLColors.gray3.getColor()?.cgColor
        view.layer.shadowColor = UIColor.black.withAlphaComponent(0.14).cgColor
        view.layer.shadowRadius = 12
        view.layer.shadowOffset = CGSize(width: 0, height: 6)
        view.layer.shadowOpacity = 1
        return view
    }()

    private(set) lazy var challengeTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "SitUp Sis Challenge"
        label.font = SLFonts.primary.getFont(ofSize: 22, weight: .bold)
        label.textColor = SLColors.label1.getColor()
        label.numberOfLines = 0
        label.setContentCompressionResistancePriority(.required, for: .vertical)
        label.setContentHuggingPriority(.required, for: .vertical)
        return label
    }()

    private(set) lazy var challengeMetaLabel: UILabel = {
        let label = UILabel()
        label.text = "Complete sit-ups to unlock selected apps."
        label.font = SLFonts.primary.getFont(ofSize: 14, weight: .medium)
        label.textColor = SLColors.label2.getColor()
        label.numberOfLines = 0
        label.setContentCompressionResistancePriority(.required, for: .vertical)
        return label
    }()

    private(set) lazy var challengeStatusLabel: UILabel = {
        let label = UILabel()
        label.text = "Sit-up challenge is ready"
        label.font = SLFonts.primary.getFont(ofSize: 13, weight: .semibold)
        label.textColor = SLColors.accent1.getColor()
        label.backgroundColor = SLColors.background2.getColor()
        label.layer.cornerRadius = 10
        label.layer.cornerCurve = .continuous
        label.layer.masksToBounds = true
        label.textAlignment = .center
        label.numberOfLines = 0
        label.setContentCompressionResistancePriority(.required, for: .vertical)
        return label
    }()

    private(set) lazy var challengeButton: SLButton = {
        let button = SLButton(style: .filled, size: .medium)
        button.setTitle("Start Sit-Up Challenge", for: .normal)
        return button
    }()

    private(set) lazy var settingsView = UIView()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        layoutUI()
    }
    
    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func layoutUI() {
        [challengeContainer, settingsView].forEach(addSubview(_:))
        [challengeIconView, challengeTitleLabel, challengeMetaLabel, challengeStatusLabel, challengeButton]
            .forEach(challengeContainer.addSubview(_:))

        challengeContainer.snp.makeConstraints {
            $0.top.equalToSuperview().offset(Layout.containerTopSpacing)
            $0.horizontalEdges.equalToSuperview().inset(Layout.containerHorizontalInset)
        }

        challengeIconView.snp.makeConstraints {
            $0.top.equalToSuperview().offset(Layout.cardInnerInset)
            $0.leading.equalToSuperview().offset(Layout.cardInnerInset)
            $0.size.equalTo(Layout.iconSize)
        }

        challengeTitleLabel.snp.makeConstraints {
            $0.centerY.equalTo(challengeIconView)
            $0.leading.equalTo(challengeIconView.snp.trailing).offset(Layout.iconToTitleSpacing)
            $0.trailing.equalToSuperview().inset(Layout.cardInnerInset)
        }

        challengeMetaLabel.snp.makeConstraints {
            $0.top.equalTo(challengeIconView.snp.bottom).offset(Layout.titleToMetaSpacing)
            $0.horizontalEdges.equalToSuperview().inset(Layout.cardInnerInset)
        }

        challengeStatusLabel.snp.makeConstraints {
            $0.top.equalTo(challengeMetaLabel.snp.bottom).offset(Layout.metaToStatusSpacing)
            $0.horizontalEdges.equalToSuperview().inset(Layout.cardInnerInset)
            $0.height.greaterThanOrEqualTo(30)
        }

        challengeButton.snp.makeConstraints {
            $0.top.equalTo(challengeStatusLabel.snp.bottom).offset(Layout.statusToButtonSpacing)
            $0.horizontalEdges.equalToSuperview().inset(Layout.cardInnerInset)
            $0.bottom.equalToSuperview().inset(Layout.cardInnerInset)
        }

        settingsView.snp.makeConstraints {
            $0.top.equalTo(challengeContainer.snp.bottom).offset(Layout.settingsTopSpacing)
            $0.bottom.equalToSuperview()
            $0.horizontalEdges.equalToSuperview()
        }
    }
}
