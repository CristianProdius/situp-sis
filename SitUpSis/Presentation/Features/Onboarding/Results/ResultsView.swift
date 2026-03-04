//
//  ResultsView.swift
//  SitUpSis
//
//  Created by Daniyar Kurmanbayev on 2024-03-07.
//

import Foundation
import UIKit
import SnapKit

final class ResultsView: SLView {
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

    private(set) lazy var resultCardView: UIView = {
        let view = UIView()
        view.backgroundColor = SLColors.backgroundElevated.getColor()
        view.layer.cornerRadius = 24
        view.layer.cornerCurve = .continuous
        view.layer.borderWidth = 1
        view.layer.borderColor = SLColors.gray3.getColor()?.cgColor
        return view
    }()

    private(set) lazy var topTitleLabel: UILabel = {
        let view = UILabel()
        view.font = SLFonts.primary.getFont(ofSize: 24, weight: .bold)
        view.numberOfLines = 0
        view.textAlignment = .center
        return view
    }()
    
    private(set) lazy var valueLabel: UILabel = {
        let view = UILabel()
        view.font = SLFonts.primary.getFont(ofSize: 60, weight: .bold)
        view.textAlignment = .center
        return view
    }()
    
    private(set) lazy var bottomTitle: UILabel = {
        let view = UILabel()
        view.font = SLFonts.primary.getFont(ofSize: 21, weight: .bold)
        view.numberOfLines = 0
        view.textAlignment = .center
        return view
    }()
    
    private(set) lazy var logoImageView = UIImageView(image: SLImages.Common.logo.getImage())
    
    private(set) lazy var cloudsImageView = UIImageView(image: SLImages.Results.clouds.getImage())
    
    private(set) lazy var imagesView: UIView = {
        let view = UIView()
        view.clipsToBounds = true
        return view
    }()

    private(set) lazy var cardStackView: UIStackView = {
        let view = UIStackView(arrangedSubviews: [topTitleLabel, valueLabel, bottomTitle, imagesView])
        view.axis = .vertical
        view.distribution = .fill
        view.alignment = .fill
        view.spacing = 16
        return view
    }()
    
    private(set) lazy var footnoteContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = SLColors.background2.getColor()?.withAlphaComponent(0.55)
        view.layer.cornerRadius = 12
        view.layer.cornerCurve = .continuous
        view.layer.masksToBounds = true
        return view
    }()

    private(set) lazy var subtitleLabel: UILabel = {
        let view = UILabel()
        view.font = SLFonts.primary.getFont(ofSize: 12, weight: .regular)
        view.text = SLTexts.Common.Footnote.assessment.localized()
        view.textAlignment = .center
        view.numberOfLines = 0
        return view
    }()
    
    private(set) lazy var button = SLButton(style: .white, size: .large)
    
    private(set) lazy var stackView: UIStackView = {
        let view = UIStackView(arrangedSubviews: [brandPillLabel, resultCardView, footnoteContainerView, button])
        view.axis = .vertical
        view.distribution = .fill
        view.alignment = .fill
        view.spacing = 14
        return view
    }()
    
    private var state: ResultsState?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        layoutUI()
    }
    
    func set(state: ResultsState) {
        self.state = state
        updateState()
    }
    
    private func layoutUI() {
        [cardStackView].forEach(resultCardView.addSubview(_:))
        footnoteContainerView.addSubview(subtitleLabel)
        addSubview(stackView)

        stackView.snp.makeConstraints({
            $0.top.equalToSuperview().offset(8)
            $0.bottom.horizontalEdges.equalToSuperview()
        })

        brandPillLabel.snp.makeConstraints {
            $0.width.equalTo(94)
            $0.height.equalTo(28)
            $0.centerX.equalToSuperview()
        }

        cardStackView.snp.makeConstraints {
            $0.edges.equalToSuperview().inset(16)
        }

        imagesView.snp.makeConstraints({
            $0.height.equalTo(170)
        })

        subtitleLabel.snp.makeConstraints({
            $0.edges.equalToSuperview().inset(UIEdgeInsets(top: 8, left: 10, bottom: 8, right: 10))
        })
        
        button.snp.makeConstraints({
            $0.width.equalToSuperview()
        })
    }
    
    private func updateState() {
        updateTexts()
        updateImages()
        
        UIView.animate(withDuration: 0.9, delay: 0, options: [.curveEaseInOut]) { [weak self] in
            self?.updateColors()
            self?.imagesView.layoutIfNeeded()
        }
    }
    
    private func updateTexts() {
        topTitleLabel.attributedText = state?.topTitle
        switch state {
        case let .spend(_, life): valueLabel.text = life
        case let .save(life): valueLabel.text = life
        default: break
        }
        bottomTitle.text = state?.bottomTitle
        button.setTitle(state?.buttonTitle, for: .normal)
    }
    
    private func updateColors() {
        backgroundColor = state?.backgroundColor
        switch state {
        case .spend:
            resultCardView.backgroundColor = SLColors.backgroundElevated.getColor()
            resultCardView.layer.borderColor = SLColors.gray3.getColor()?.cgColor
            footnoteContainerView.backgroundColor = SLColors.background2.getColor()?.withAlphaComponent(0.55)
        case .save:
            resultCardView.backgroundColor = SLColors.white.getColor()?.withAlphaComponent(0.14)
            resultCardView.layer.borderColor = SLColors.white.getColor()?.withAlphaComponent(0.24).cgColor
            footnoteContainerView.backgroundColor = SLColors.white.getColor()?.withAlphaComponent(0.16)
        default:
            break
        }

        valueLabel.textColor = state?.valueColor
        bottomTitle.textColor = state?.textColor
        subtitleLabel.textColor = state?.textColor

        button.setBackgroundColor(color: state?.buttonColor, forState: .normal)
        button.setBackgroundColor(color: state?.buttonColor?.withAlphaComponent(0.5), forState: .highlighted)
        button.setBackgroundColor(color: state?.buttonColor?.withAlphaComponent(0.5), forState: .disabled)
        button.setTitleColor(SLColors.black.getColor(), for: .normal)
    }
    
    private func updateImages() {
        switch state {
        case .spend:
            [logoImageView, cloudsImageView].forEach {
                $0.layer.removeAllAnimations()
                $0.removeFromSuperview()
            }
        case .save:
            if cloudsImageView.superview == nil {
                imagesView.addSubview(cloudsImageView)
            }
            if logoImageView.superview == nil {
                imagesView.addSubview(logoImageView)
            }
            
            logoImageView.snp.remakeConstraints({
                let logoSize = 64.0
                let logoOffset = -((Constants.screenSize.width/2)+(logoSize/2))
                $0.size.equalTo(logoSize)
                $0.centerX.equalToSuperview().offset(logoOffset)
                $0.top.equalToSuperview().offset(-(29+logoOffset))
            })
            
            cloudsImageView.snp.remakeConstraints({
                let width = 532
                $0.width.equalTo(width)
                $0.verticalEdges.equalToSuperview()
                $0.centerX.equalToSuperview().offset(width)
            })
            
            imagesView.layoutIfNeeded()
            
            logoImageView.snp.remakeConstraints({
                $0.size.equalTo(64)
                $0.centerX.equalToSuperview()
                $0.top.equalToSuperview().offset(29)
            })
            
            cloudsImageView.snp.remakeConstraints({
                let width = 532
                $0.width.equalTo(width)
                $0.verticalEdges.equalToSuperview()
                $0.centerX.equalToSuperview()
            })
        default: break
        }
    }
}
