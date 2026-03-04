//
//  WelcomeScreenView.swift
//  SitUpSis
//
//  Created by Daniyar Kurmanbayev on 2023-05-31.
//

import Foundation
import UIKit
import SnapKit

final class WelcomeScreenView: SLView {
    private(set) lazy var brandPillLabel: UILabel = {
        let view = UILabel()
        view.font = SLFonts.primary.getFont(ofSize: 12, weight: .bold)
        view.textColor = SLColors.black.getColor()
        view.backgroundColor = SLColors.white.getColor()
        view.layer.cornerRadius = 14
        view.layer.cornerCurve = .continuous
        view.layer.masksToBounds = true
        view.textAlignment = .center
        view.text = "SitUp Sis"
        return view
    }()

    private(set) lazy var mainImageContainer: UIView = {
        let view = UIView()
        view.backgroundColor = SLColors.white.getColor()?.withAlphaComponent(0.14)
        view.layer.cornerRadius = 26
        view.layer.cornerCurve = .continuous
        view.layer.borderWidth = 1
        view.layer.borderColor = SLColors.white.getColor()?.withAlphaComponent(0.24).cgColor
        return view
    }()

    private(set) lazy var mainImage: UIImageView = {
        let view = UIImageView()
        view.image = SLImages.WelcomeScreen.main.getImage()
        view.contentMode = .scaleAspectFit
        return view
    }()

    private(set) lazy var titleLabel: UILabel = {
        let view = UILabel()
        view.font = SLFonts.primary.getFont(ofSize: 36, weight: .bold)
        view.textColor = SLColors.white.getColor()
        view.text = SLTexts.WelcomeScreen.title.localized()
        view.textAlignment = .center
        view.numberOfLines = 0
        return view
    }()

    private(set) lazy var subtitleLabel: UILabel = {
        let view = UILabel()
        view.font = SLFonts.primary.getFont(ofSize: 20, weight: .semibold)
        view.textColor = SLColors.white.getColor()?.withAlphaComponent(0.9)
        view.text = SLTexts.WelcomeScreen.subtitle.localized()
        view.numberOfLines = 0
        view.textAlignment = .center
        return view
    }()

    private(set) lazy var titlesStack: UIStackView = {
        let view = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel])
        view.axis = .vertical
        view.spacing = 10
        view.alignment = .fill
        return view
    }()

    private(set) lazy var mainButton: SLButton = {
        let view = SLButton(style: .white, size: .large)
        return view
    }()

    private(set) lazy var mainStack: UIStackView = {
        let view = UIStackView(arrangedSubviews: [brandPillLabel, mainImageContainer, titlesStack, mainButton, bottomLabel])
        view.axis = .vertical
        view.spacing = 20
        view.alignment = .fill
        view.clipsToBounds = false
        return view
    }()

    lazy var bottomLabel: UILabel = {
        let view = UILabel()
        view.numberOfLines = 0
        view.textAlignment = .center
        view.font = SLFonts.primary.getFont(ofSize: 12, weight: .regular)
        view.textColor = SLColors.white.getColor()?.withAlphaComponent(0.88)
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
        backgroundColor = SLColors.accent1Static.getColor()

        [mainStack].forEach(addSubview(_:))
        mainImageContainer.addSubview(mainImage)

        mainStack.snp.makeConstraints {
            $0.top.equalToSuperview().offset(8)
            $0.bottom.equalToSuperview()
            $0.horizontalEdges.equalToSuperview()
        }

        brandPillLabel.snp.makeConstraints {
            $0.width.equalTo(94)
            $0.height.equalTo(28)
            $0.centerX.equalToSuperview()
        }

        mainImageContainer.snp.makeConstraints {
            $0.height.lessThanOrEqualTo(340)
        }

        mainImage.snp.makeConstraints {
            $0.edges.equalToSuperview().inset(12)
            $0.height.equalTo(mainImage.snp.width).multipliedBy(0.88).priority(.high)
        }

        mainButton.snp.makeConstraints {
            $0.left.right.equalToSuperview().priority(.high)
            $0.width.equalToSuperview()
        }

        bottomLabel.snp.makeConstraints {
            $0.horizontalEdges.equalToSuperview().inset(8)
        }
    }
}
