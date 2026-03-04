//
//  BenefitsView.swift
//  SitUpSis
//
//  Created by Daniyar Kurmanbayev on 2024-03-12.
//

import Foundation
import UIKit
import SnapKit

final class BenefitsView: SLView {
    private(set) lazy var iconContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = SLColors.accent3.getColor()
        view.layer.cornerRadius = 20
        view.layer.cornerCurve = .continuous
        return view
    }()

    private(set) lazy var iconView: UIImageView = {
        let view = UIImageView(image: UIImage(systemName: "sparkles"))
        view.tintColor = SLColors.accent1.getColor()
        view.contentMode = .scaleAspectFit
        return view
    }()

    private(set) lazy var benefitsCardView: UIView = {
        let view = UIView()
        view.backgroundColor = SLColors.backgroundElevated.getColor()
        view.layer.cornerRadius = 24
        view.layer.cornerCurve = .continuous
        view.layer.borderWidth = 1
        view.layer.borderColor = SLColors.gray3.getColor()?.cgColor
        view.layer.shadowColor = UIColor.black.withAlphaComponent(0.08).cgColor
        view.layer.shadowRadius = 12
        view.layer.shadowOffset = CGSize(width: 0, height: 6)
        view.layer.shadowOpacity = 1
        return view
    }()

    private(set) lazy var titleLabel: UILabel = {
        let view = UILabel()
        view.font = SLFonts.primary.getFont(ofSize: 34, weight: .bold)
        view.textColor = SLColors.accent1.getColor()
        view.text = SLTexts.Benefits.title.localized()
        view.textAlignment = .left
        view.numberOfLines = 0
        return view
    }()
    
    private(set) lazy var tableView: UITableView = {
        let view = UITableView()
        view.register(BenefitsTableCell.self, forCellReuseIdentifier: String(describing: BenefitsTableCell.self))
        view.register(SLTableViewSpacerCell.self, forCellReuseIdentifier: SLTableViewSpacerCell.reuseIdentifier)
        view.separatorStyle = .none
        view.backgroundColor = .clear
        view.isScrollEnabled = false
        return view
    }()
    
    private(set) lazy var cardStackView: UIStackView = {
        let view = UIStackView(arrangedSubviews: [titleLabel, tableView])
        view.axis = .vertical
        view.distribution = .fill
        view.alignment = .fill
        view.spacing = 20
        return view
    }()
    
    private(set) lazy var footnoteLabel: UILabel = {
        let view = UILabel()
        view.font = SLFonts.primary.getFont(ofSize: 12, weight: .regular)
        view.textColor = SLColors.gray1.getColor()
        view.text = SLTexts.Common.Footnote.assessment.localized()
        view.textAlignment = .center
        view.numberOfLines = 0
        view.backgroundColor = SLColors.background2.getColor()
        view.layer.cornerRadius = 12
        view.layer.cornerCurve = .continuous
        view.layer.masksToBounds = true
        return view
    }()
    
    private(set) lazy var button: SLButton = {
        let view = SLButton(style: .filled, size: .large)
        view.setTitle(SLTexts.Button.continue_.localized(), for: .normal)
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
        [iconContainerView, benefitsCardView, footnoteLabel, button].forEach(addSubview(_:))
        iconContainerView.addSubview(iconView)
        benefitsCardView.addSubview(cardStackView)

        iconContainerView.snp.makeConstraints({
            $0.top.equalToSuperview().offset(8)
            $0.centerX.equalToSuperview()
            $0.size.equalTo(40)
        })

        iconView.snp.makeConstraints({
            $0.center.equalToSuperview()
            $0.size.equalTo(18)
        })
        
        button.snp.makeConstraints({
            $0.bottom.horizontalEdges.equalToSuperview()
        })
        
        footnoteLabel.snp.makeConstraints({
            $0.bottom.equalTo(button.snp.top).offset(-14)
            $0.horizontalEdges.equalToSuperview().inset(4)
            $0.height.greaterThanOrEqualTo(40)
        })
        
        benefitsCardView.snp.makeConstraints({
            $0.top.equalTo(iconContainerView.snp.bottom).offset(12)
            $0.horizontalEdges.equalToSuperview()
            $0.bottom.lessThanOrEqualTo(footnoteLabel.snp.top).offset(-14)
        })
        
        cardStackView.snp.makeConstraints({
            $0.edges.equalToSuperview().inset(16)
        })
        
        tableView.snp.makeConstraints({
            $0.height.equalTo(1)
        })
    }
}
