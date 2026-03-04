//
//  IntroductionView.swift
//  SitUpSis
//
//  Created by Daniyar Kurmanbayev on 2024-03-10.
//

import Foundation
import UIKit
import SnapKit

final class IntroductionView: SLView {
    private(set) lazy var brandPillLabel: UILabel = {
        let view = UILabel()
        view.font = SLFonts.primary.getFont(ofSize: 12, weight: .bold)
        view.textColor = SLColors.black.getColor()
        view.backgroundColor = SLColors.white.getColor()
        view.layer.cornerRadius = 14
        view.layer.cornerCurve = .continuous
        view.layer.masksToBounds = true
        view.text = "SitUp Sis"
        view.textAlignment = .center
        return view
    }()

    private(set) lazy var carouselCardView: UIView = {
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

    private(set) lazy var collectionView: UICollectionView = {
        let collectionViewLayout = UICollectionViewFlowLayout()
        collectionViewLayout.scrollDirection = .horizontal
        collectionViewLayout.sectionInset = .init(top: 0, left: 12, bottom: 0, right: 12)
        collectionViewLayout.minimumLineSpacing = 0
        let view = UICollectionView(frame: .zero, collectionViewLayout: collectionViewLayout)
        view.register(IntroductionCollectionCell.self, forCellWithReuseIdentifier: String(describing: IntroductionCollectionCell.self))
        view.showsHorizontalScrollIndicator = false
        view.backgroundColor = .clear
        view.isPagingEnabled = true
        return view
    }()

    private(set) lazy var pageControlContainer: UIView = {
        let view = UIView()
        view.backgroundColor = SLColors.background2.getColor()
        view.layer.cornerRadius = 14
        view.layer.cornerCurve = .continuous
        return view
    }()
    
    private(set) lazy var pageControl: UIPageControl = {
        let view = UIPageControl()
        view.pageIndicatorTintColor = SLColors.gray4.getColor()
        view.currentPageIndicatorTintColor = SLColors.accent1.getColor()
        view.backgroundStyle = .minimal
        return view
    }()
    
    private(set) lazy var button: SLButton = {
        let view = SLButton(style: .filled, size: .large)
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
        [brandPillLabel, carouselCardView, pageControlContainer, button].forEach(addSubview(_:))
        carouselCardView.addSubview(collectionView)
        pageControlContainer.addSubview(pageControl)

        brandPillLabel.snp.makeConstraints {
            $0.top.equalToSuperview().offset(8)
            $0.centerX.equalToSuperview()
            $0.width.equalTo(94)
            $0.height.equalTo(28)
        }

        carouselCardView.snp.makeConstraints {
            $0.top.equalTo(brandPillLabel.snp.bottom).offset(12)
            $0.horizontalEdges.equalToSuperview()
            $0.bottom.equalTo(pageControlContainer.snp.top).offset(-14)
        }

        collectionView.snp.makeConstraints {
            $0.edges.equalToSuperview().inset(12)
        }
        
        button.snp.makeConstraints({
            $0.bottom.horizontalEdges.equalToSuperview()
        })
        
        pageControlContainer.snp.makeConstraints({
            $0.bottom.equalTo(button.snp.top).offset(-16)
            $0.centerX.equalToSuperview()
            $0.height.equalTo(28)
            $0.width.greaterThanOrEqualTo(76)
        })

        pageControl.snp.makeConstraints({
            $0.edges.equalToSuperview().inset(UIEdgeInsets(top: 2, left: 10, bottom: 2, right: 10))
        })
    }
}
