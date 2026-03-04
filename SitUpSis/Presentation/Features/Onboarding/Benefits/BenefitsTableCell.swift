//
//  BenefitsTableCell.swift
//  SitUpSis
//
//  Created by Daniyar Kurmanbayev on 2024-03-12.
//

import Foundation
import UIKit
import SnapKit

final class BenefitsTableCell: UITableViewCell {
    private(set) lazy var containerView: UIView = {
        let view = UIView()
        view.backgroundColor = SLColors.background2.getColor()
        view.layer.cornerRadius = 14
        view.layer.cornerCurve = .continuous
        view.layer.borderWidth = 1
        view.layer.borderColor = SLColors.gray3.getColor()?.cgColor
        return view
    }()

    private(set) lazy var iconContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = SLColors.accent3.getColor()
        view.layer.cornerRadius = 16
        view.layer.cornerCurve = .continuous
        return view
    }()

    private(set) lazy var iconView: UIImageView = {
        let view = UIImageView()
        view.contentMode = .scaleAspectFit
        return view
    }()
    
    private(set) lazy var titleLabel: UILabel = {
        let view = UILabel()
        view.font = SLFonts.primary.getFont(ofSize: 16, weight: .semibold)
        view.textColor = SLColors.label1.getColor()
        view.adjustsFontSizeToFitWidth = true
        view.minimumScaleFactor = 0.85
        view.numberOfLines = 1
        return view
    }()
    
    private(set) lazy var subtitleLabel: UILabel = {
        let view = UILabel()
        view.font = SLFonts.primary.getFont(ofSize: 13, weight: .regular)
        view.textColor = SLColors.label2.getColor()
        view.adjustsFontSizeToFitWidth = true
        view.minimumScaleFactor = 0.85
        view.numberOfLines = 1
        return view
    }()
    
    private(set) lazy var labelsStack: UIStackView = {
        let view = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel])
        view.axis = .vertical
        view.distribution = .fill
        view.alignment = .fill
        view.spacing = 3
        return view
    }()
    
    private var benefitType: BenefitType? {
        didSet { reload() }
    }
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        
        layoutUI()
    }
    
    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        
        benefitType = nil
    }
    
    func set(benefitType: BenefitType?) {
        self.benefitType = benefitType
    }
    
    private func layoutUI() {
        backgroundColor = .clear
        selectionStyle = .none
        
        contentView.addSubview(containerView)
        containerView.snp.makeConstraints({
            $0.verticalEdges.equalToSuperview().inset(4)
            $0.horizontalEdges.equalToSuperview()
        })

        [iconContainerView, labelsStack].forEach(containerView.addSubview(_:))
        iconContainerView.addSubview(iconView)
        
        iconContainerView.snp.makeConstraints({
            $0.left.equalToSuperview().offset(10)
            $0.centerY.equalToSuperview()
            $0.size.equalTo(32)
        })

        iconView.snp.makeConstraints({
            $0.center.equalToSuperview()
            $0.size.equalTo(20)
        })
        
        labelsStack.snp.makeConstraints({
            $0.left.equalTo(iconContainerView.snp.right).offset(12)
            $0.right.equalToSuperview().inset(12)
            $0.verticalEdges.equalToSuperview().inset(9)
        })
    }
    
    private func reload() {
        iconView.image = benefitType?.image
        titleLabel.text = benefitType?.title
        subtitleLabel.text = benefitType?.subtitle
    }
}
