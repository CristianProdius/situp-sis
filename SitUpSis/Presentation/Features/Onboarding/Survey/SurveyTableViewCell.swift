//
//  SurveyTableViewCell.swift
//  SitUpSis
//
//  Created by Daniyar Kurmanbayev on 2024-03-07.
//

import Foundation
import UIKit
import SnapKit

class SurveyTableViewCell: UITableViewCell {
    private(set) lazy var titleLabel: UILabel = {
        let view = UILabel()
        view.font = SLFonts.primary.getFont(ofSize: 16, weight: .semibold)
        view.textColor = SLColors.label1.getColor()
        view.numberOfLines = 2
        return view
    }()
    
    private(set) lazy var containerView: UIView = {
        let view = UIView()
        view.backgroundColor = SLColors.background2.getColor()
        view.layer.cornerRadius = 16
        view.layer.cornerCurve = .continuous
        view.layer.borderWidth = 1
        view.layer.borderColor = SLColors.gray3.getColor()?.cgColor
        return view
    }()

    private(set) lazy var chevronView: UIImageView = {
        let view = UIImageView(image: SLImages.Common.Arrows.Chevron.right.getImage())
        view.tintColor = SLColors.gray1.getColor()
        view.contentMode = .scaleAspectFit
        return view
    }()
    
    private var answer: SurveyQuestion.Answer? {
        didSet {
            titleLabel.text = answer?.title
        }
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
        
        answer = nil
    }
    
    private func layoutUI() {
        selectionStyle = .none
        backgroundColor = .clear
        
        contentView.addSubview(containerView)
        containerView.snp.makeConstraints({
            $0.verticalEdges.equalToSuperview().inset(4)
            $0.horizontalEdges.equalToSuperview()
        })
        
        [titleLabel, chevronView].forEach(containerView.addSubview(_:))

        chevronView.snp.makeConstraints {
            $0.trailing.equalToSuperview().inset(12)
            $0.centerY.equalToSuperview()
            $0.size.equalTo(14)
        }

        titleLabel.snp.makeConstraints({
            $0.leading.equalToSuperview().offset(14)
            $0.trailing.lessThanOrEqualTo(chevronView.snp.leading).offset(-10)
            $0.centerY.equalToSuperview()
        })
    }
    
    func set(answer: SurveyQuestion.Answer) {
        self.answer = answer
    }
    
    override func setHighlighted(_ highlighted: Bool, animated: Bool) {
        containerView.backgroundColor = highlighted
        ? SLColors.accent3.getColor()
        : SLColors.background2.getColor()
        titleLabel.textColor = highlighted ? SLColors.accent1.getColor() : SLColors.label1.getColor()
    }
}
