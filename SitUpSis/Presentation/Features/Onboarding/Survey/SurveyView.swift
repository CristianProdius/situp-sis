//
//  SurveyView.swift
//  SitUpSis
//
//  Created by Daniyar Kurmanbayev on 2024-03-06.
//

import Foundation
import UIKit
import SnapKit

final class SurveyView: SLView {
    private(set) lazy var iconContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = SLColors.accent3.getColor()
        view.layer.cornerRadius = 20
        view.layer.cornerCurve = .continuous
        return view
    }()

    private(set) lazy var iconView: UIImageView = {
        let view = UIImageView(image: UIImage(systemName: "checklist"))
        view.tintColor = SLColors.accent1.getColor()
        view.contentMode = .scaleAspectFit
        return view
    }()

    private(set) lazy var questionCardView: UIView = {
        let view = UIView()
        view.backgroundColor = SLColors.backgroundElevated.getColor()
        view.layer.cornerRadius = 22
        view.layer.cornerCurve = .continuous
        view.layer.borderWidth = 1
        view.layer.borderColor = SLColors.gray3.getColor()?.cgColor
        return view
    }()

    private(set) lazy var titleLabel: UILabel = {
        let view = UILabel()
        view.font = SLFonts.primary.getFont(ofSize: 26, weight: .bold)
        view.textColor = SLColors.label1.getColor()
        view.text = question.title
        view.textAlignment = .center
        view.numberOfLines = 0
        return view
    }()
    
    private(set) lazy var subtitleLabel: UILabel = {
        let view = UILabel()
        view.font = SLFonts.primary.getFont(ofSize: 14, weight: .regular)
        view.textColor = SLColors.label2.getColor()
        view.text = question.subtitle
        view.textAlignment = .center
        view.numberOfLines = 0
        return view
    }()

    private(set) lazy var titleStackView: UIStackView = {
        let view = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel])
        view.axis = .vertical
        view.alignment = .fill
        view.spacing = 10
        return view
    }()

    private(set) lazy var answersCardView: UIView = {
        let view = UIView()
        view.backgroundColor = SLColors.backgroundElevated.getColor()
        view.layer.cornerRadius = 22
        view.layer.cornerCurve = .continuous
        view.layer.borderWidth = 1
        view.layer.borderColor = SLColors.gray3.getColor()?.cgColor
        view.layer.shadowColor = UIColor.black.withAlphaComponent(0.08).cgColor
        view.layer.shadowRadius = 12
        view.layer.shadowOffset = CGSize(width: 0, height: 6)
        view.layer.shadowOpacity = 1
        return view
    }()
    
    private(set) lazy var tableView: UITableView = {
        let view = UITableView()
        view.register(SurveyTableViewCell.self, forCellReuseIdentifier: String(describing: SurveyTableViewCell.self))
        view.rowHeight = 64
        view.separatorStyle = .none
        view.backgroundColor = .clear
        view.isScrollEnabled = false
        return view
    }()
    
    private(set) lazy var stackView: UIStackView = {
        let view = UIStackView(arrangedSubviews: [iconContainerView, questionCardView, answersCardView])
        view.axis = .vertical
        view.distribution = .fill
        view.alignment = .fill
        view.spacing = 14
        return view
    }()
    
    private let question: SurveyQuestion
    
    init(question: SurveyQuestion) {
        self.question = question
        
        super.init(frame: .zero)
        
        layoutUI()
    }
    
    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func layoutUI() {
        addSubview(stackView)
        iconContainerView.addSubview(iconView)
        questionCardView.addSubview(titleStackView)
        answersCardView.addSubview(tableView)

        stackView.snp.makeConstraints({
            $0.top.equalToSuperview().offset(8)
            $0.horizontalEdges.equalToSuperview()
            $0.bottom.lessThanOrEqualToSuperview()
        })

        iconContainerView.snp.makeConstraints {
            $0.size.equalTo(40)
            $0.centerX.equalToSuperview()
        }

        iconView.snp.makeConstraints {
            $0.center.equalToSuperview()
            $0.size.equalTo(20)
        }

        titleStackView.snp.makeConstraints {
            $0.edges.equalToSuperview().inset(16)
        }

        tableView.snp.makeConstraints {
            $0.horizontalEdges.equalToSuperview().inset(12)
            $0.verticalEdges.equalToSuperview().inset(12)
            $0.height.equalTo(1)
        }
    }
    
    func setTableView(height: CGFloat) {
        tableView.snp.updateConstraints({
            $0.height.equalTo(height)
        })
    }
}
