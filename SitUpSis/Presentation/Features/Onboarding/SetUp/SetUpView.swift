//
//  SetUpView.swift
//  SitUpSis
//
//  Created by Daniyar Kurmanbayev on 2023-09-22.
//

import Foundation
import SnapKit
import UIKit

final class SetUpView: SLView {
    private let state: State

    private(set) lazy var contentCardView: UIView = {
        let view = UIView()
        view.backgroundColor = SLColors.backgroundElevated.getColor()
        view.layer.cornerRadius = 24
        view.layer.cornerCurve = .continuous
        view.layer.borderWidth = 1
        view.layer.borderColor = SLColors.gray3.getColor()?.cgColor
        view.layer.shadowColor = UIColor.black.withAlphaComponent(0.1).cgColor
        view.layer.shadowRadius = 14
        view.layer.shadowOffset = CGSize(width: 0, height: 8)
        view.layer.shadowOpacity = 1
        return view
    }()

    private(set) lazy var iconContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = SLColors.background2.getColor()
        view.layer.cornerRadius = 17
        view.layer.cornerCurve = .continuous
        return view
    }()

    private(set) lazy var iconView: UIImageView = {
        let view = UIImageView(image: UIImage(systemName: "figure.core.training"))
        view.tintColor = SLColors.accent1.getColor()
        view.contentMode = .scaleAspectFit
        return view
    }()
    
    private(set) lazy var largeTitleView: SLLargeTitleView = {
        let view = SLLargeTitleView()
        view.title = state.title
        view.subtitle = state.subtitle
        return view
    }()

    private(set) lazy var button: SLButton = {
        let view = SLButton(style: .filled, size: .large)
        view.setTitle(state.buttonTitle, for: .normal)
        return view
    }()

    init(state: State) {
        self.state = state
        
        super.init(frame: .zero)

        layoutUI()
    }

    private func layoutUI() {
        [contentCardView, button].forEach(addSubview(_:))
        [iconContainerView, largeTitleView].forEach(contentCardView.addSubview(_:))
        iconContainerView.addSubview(iconView)

        button.snp.makeConstraints {
            $0.bottom.horizontalEdges.equalToSuperview()
        }

        contentCardView.snp.makeConstraints {
            $0.top.equalToSuperview().offset(8)
            $0.horizontalEdges.equalToSuperview()
            $0.bottom.equalTo(button.snp.top).offset(-16)
        }

        iconContainerView.snp.makeConstraints {
            $0.top.equalToSuperview().offset(16)
            $0.leading.equalToSuperview().offset(16)
            $0.size.equalTo(34)
        }

        iconView.snp.makeConstraints {
            $0.center.equalToSuperview()
            $0.size.equalTo(18)
        }

        largeTitleView.snp.makeConstraints {
            $0.top.equalTo(iconContainerView.snp.bottom).offset(10)
            $0.horizontalEdges.bottom.equalToSuperview()
        }
    }
}

extension SetUpView {
    enum State {
        case setUp
        case modify
        case adjust
        
        var title: String {
            switch self {
            case .setUp: return SLTexts.SetUp.Title.setUp.localized()
            case .modify: return SLTexts.SetUp.Title.modify.localized()
            case .adjust: return SLTexts.SetUp.Title.adjust.localized()
            }
        }
        
        var subtitle: String {
            switch self {
            case .setUp: return SLTexts.SetUp.Subtitle.setUp.localized()
            case .modify: return SLTexts.SetUp.Subtitle.modify.localized()
            case .adjust: return SLTexts.SetUp.Subtitle.adjust.localized()
            }
        }
        
        var buttonTitle: String {
            switch self {
            case .setUp: return SLTexts.SetUp.ButtonTitle.setUp.localized()
            case .modify: return SLTexts.SetUp.ButtonTitle.modify.localized()
            case .adjust: return SLTexts.SetUp.ButtonTitle.adjust.localized()
            }
        }
    }
}
