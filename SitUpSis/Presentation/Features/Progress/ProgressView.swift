//
//  ProgressView.swift
//  SitUpSis
//
//  Created by Daniyar Kurmanbayev on 2023-08-02.
//

import Foundation
import SnapKit
import UIKit

final class ProgressView: SLBaseView {
    private(set) lazy var dateSwitcherView = SLDateSwitcherView()

    private(set) lazy var dateCardView: UIView = {
        let view = UIView()
        view.backgroundColor = SLColors.backgroundElevated.getColor()
        view.layer.cornerRadius = 18
        view.layer.cornerCurve = .continuous
        view.layer.borderWidth = 1
        view.layer.borderColor = SLColors.gray3.getColor()?.cgColor
        return view
    }()

    private(set) lazy var reportCardView: UIView = {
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

    private(set) lazy var reportView = UIView()
    
    private(set) lazy var stackView: UIStackView = {
        let view = UIStackView(arrangedSubviews: [dateCardView, reportCardView])
        view.axis = .vertical
        view.distribution = .fill
        view.alignment = .fill
        view.spacing = 12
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
        [stackView, button].forEach(addSubview(_:))
        dateCardView.addSubview(dateSwitcherView)
        reportCardView.addSubview(reportView)
        
        stackView.snp.makeConstraints({
            $0.top.equalToSuperview().offset(16)
            $0.horizontalEdges.equalToSuperview().inset(16)
            $0.bottom.equalToSuperview()
        })

        dateCardView.snp.makeConstraints {
            $0.height.equalTo(56)
        }

        dateSwitcherView.snp.makeConstraints {
            $0.edges.equalToSuperview().inset(12)
        }

        reportView.snp.makeConstraints({
            $0.edges.equalToSuperview().inset(1)
        })

        button.snp.makeConstraints {
            $0.bottom.equalTo(safeAreaLayoutGuide)
            $0.horizontalEdges.equalToSuperview().inset(16)
        }
    }

    func addTopOffset(_ add: Bool) {
        guard add else { return }
        titleLabel.snp.updateConstraints {
            $0.top.equalTo(safeAreaLayoutGuide).offset(16)
        }
    }

    func setDateSwitcherHidden(_ hidden: Bool) {
        dateCardView.isHidden = hidden
        dateSwitcherView.isHidden = hidden
    }
}
