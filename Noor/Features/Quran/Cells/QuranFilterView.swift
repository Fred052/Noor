//
//  QuranFilterView.swift
//  Noor
//
//  Created by Ferid Suleymanzade on 19.11.26.
//

import UIKit

class QuranFilterView: UIView {
    
    var onChipSelect: ((Int) -> Void)?
    
    private var chipTitles: [String] = []
    private var selectedChipIndex = 0
    
    private lazy var segmentedControl: UISegmentedControl = {
        let control =  UISegmentedControl(items: ["Surahs", "Juz", "Bookmarks"])
        control.selectedSegmentIndex = 0
        control.selectedSegmentTintColor = .white
        control.backgroundColor = UIColor.green1.withAlphaComponent(0.07)
        control.setTitleTextAttributes([.foregroundColor: UIColor.muted,
                                        .font: UIFont.systemFont(ofSize: 14, weight: .medium)],
                                       for:  .normal)
        control.setTitleTextAttributes([.foregroundColor: UIColor.green1,
                                        .font: UIFont.systemFont(ofSize: 14, weight: .semibold)],
                                       for: .selected)
        control.translatesAutoresizingMaskIntoConstraints = false
        return control
    }()
    
    private lazy var chipsCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumInteritemSpacing = 8
        layout.minimumLineSpacing = 8
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.contentInset = UIEdgeInsets(top: 0, left: 20, bottom: 0, right: 20)
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(FilterChipCell.self, forCellWithReuseIdentifier: FilterChipCell.identifier)
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        return collectionView
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        configureUI()
        configureConstraints()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configure(chipTitles: [String], selectedChipIndex: Int) {
        self.chipTitles = chipTitles
        self.selectedChipIndex = selectedChipIndex
        chipsCollectionView.reloadData()
    }
    
    private func configureUI() {
        addSubview(segmentedControl)
        addSubview(chipsCollectionView)
    }
    
    private func configureConstraints() {
        NSLayoutConstraint.activate([
            segmentedControl.topAnchor.constraint(equalTo: topAnchor, constant: 12),
            segmentedControl.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            segmentedControl.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
            segmentedControl.heightAnchor.constraint(equalToConstant: 40),

            chipsCollectionView.topAnchor.constraint(equalTo: segmentedControl.bottomAnchor, constant: 12),
            chipsCollectionView.leadingAnchor.constraint(equalTo: leadingAnchor),
            chipsCollectionView.trailingAnchor.constraint(equalTo: trailingAnchor),
            chipsCollectionView.heightAnchor.constraint(equalToConstant: 36),
            chipsCollectionView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -8)
        ])
    }
}

extension QuranFilterView: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        chipTitles.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: FilterChipCell.identifier, for: indexPath) as! FilterChipCell
        cell.configure(title: chipTitles[indexPath.item], isSelected: indexPath.item ==  selectedChipIndex)
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let title = chipTitles[indexPath.item]
        let textWidth = (title as NSString).size(withAttributes: [
            .font: UIFont.systemFont(ofSize: 14, weight: .medium)
        ]).width
        let isSelected = indexPath.item == selectedChipIndex
        let width = ceil(textWidth) + (isSelected ? 46 : 28)
        return CGSize(width: width, height: 36)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        selectedChipIndex = indexPath.item
        collectionView.reloadData()
        onChipSelect?(indexPath.item)
    }
}
