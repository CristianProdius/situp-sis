//
//  IntroductionCollectionCell.swift
//  SitUpSis
//
//  Created by Daniyar Kurmanbayev on 2024-03-10.
//

import Foundation
import UIKit
import SnapKit

final class IntroductionCollectionCell: UICollectionViewCell {
    private(set) lazy var containerView: UIView = {
        let view = UIView()
        view.backgroundColor = SLColors.background2.getColor()
        view.layer.cornerRadius = 20
        view.layer.cornerCurve = .continuous
        view.layer.borderWidth = 1
        view.layer.borderColor = SLColors.gray3.getColor()?.cgColor
        return view
    }()

    private(set) lazy var imageContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = SLColors.backgroundElevated.getColor()
        view.layer.cornerRadius = 16
        view.layer.cornerCurve = .continuous
        view.layer.borderWidth = 1
        view.layer.borderColor = SLColors.gray3.getColor()?.cgColor
        return view
    }()

    private(set) lazy var screenImageView: UIImageView = {
        let view = UIImageView()
        view.contentMode = .scaleAspectFit
        return view
    }()
    
    private(set) lazy var titleLabel: UILabel = {
        let view = UILabel()
        view.font = SLFonts.primary.getFont(ofSize: 23, weight: .bold)
        view.textColor = SLColors.accent1.getColor()
        view.textAlignment = .center
        view.numberOfLines = 0
        return view
    }()
    
    private(set) lazy var subtitleLabel: UILabel = {
        let view = UILabel()
        view.font = SLFonts.primary.getFont(ofSize: 16, weight: .regular)
        view.textColor = SLColors.label2.getColor()
        view.textAlignment = .center
        view.numberOfLines = 0
        return view
    }()

    private(set) lazy var textStackView: UIStackView = {
        let view = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel])
        view.axis = .vertical
        view.distribution = .fill
        view.alignment = .fill
        view.spacing = 10
        return view
    }()

    var state: IntroductionState? {
        didSet { updateState() }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        layoutUI()
    }
    
    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func prepareForReuse() {
        state = nil
    }
    
    private func updateState() {
        screenImageView.image = state?.image
        titleLabel.text = state?.title
        subtitleLabel.text = state?.subtitle
    }
    
    func layoutUI() {
        backgroundColor = .clear
        contentView.backgroundColor = .clear

        contentView.addSubview(containerView)
        containerView.snp.makeConstraints({
            $0.edges.equalToSuperview()
        })

        [imageContainerView, textStackView].forEach(containerView.addSubview(_:))
        imageContainerView.addSubview(screenImageView)

        imageContainerView.snp.makeConstraints({
            $0.top.horizontalEdges.equalToSuperview().inset(12)
            $0.height.equalTo(imageContainerView.snp.width).multipliedBy(1.22).priority(.high)
        })

        screenImageView.snp.makeConstraints({
            $0.edges.equalToSuperview().inset(10)
        })

        textStackView.snp.makeConstraints({
            $0.top.equalTo(imageContainerView.snp.bottom).offset(14)
            $0.horizontalEdges.equalToSuperview().inset(14)
            $0.bottom.equalToSuperview().inset(14)
        })
    }
}
