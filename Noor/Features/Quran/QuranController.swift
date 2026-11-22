//
//  QuranController.swift
//  Noor
//
//  Created by Ferid Suleymanzade on 19.11.26.
//

import UIKit

final class QuranController: BaseController {
    private lazy var filterBarButton: UIBarButtonItem = {
        let button = UIButton(type: .system)
        let icon = UIImage(named: "iconFilter")?.resized(to: CGSize(width: 22, height: 22))
        button.setImage(icon, for: .normal)
        button.tintColor = .ink
        button.backgroundColor = .white
        button.layer.cornerRadius = 22
        button.layer.borderWidth = 1
        button.layer.borderColor = UIColor.line.cgColor
        button.addTarget(self, action: #selector(filterTapped), for: .touchUpInside)
        button.widthAnchor.constraint(equalToConstant: 44).isActive = true
        button.heightAnchor.constraint(equalToConstant: 44).isActive = true
        button.translatesAutoresizingMaskIntoConstraints = false
        return UIBarButtonItem(customView: button)
    }()
    
    private lazy var filterView: QuranFilterView = {
        let view = QuranFilterView()
        view.onChipSelect = { [weak self] index in
            self?.viewModel.selectSort(at: index)
        }
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumLineSpacing = 0
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.showsVerticalScrollIndicator = false
        collectionView.keyboardDismissMode = .onDrag
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(SurahCell.self, forCellWithReuseIdentifier: SurahCell.identifier)
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        return collectionView
    }()
    
    private let viewModel: QuranViewModel
    
    var onSurahSelected: ((Surah) -> Void)?
    var onFilterTap: (() -> Void)?
    
    init(viewModel: QuranViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func configureUI() {
        navigationItem.searchController = UISearchController(searchResultsController: nil)
        title = "Quran"
        navigationItem.rightBarButtonItem = filterBarButton
        view.addSubview(filterView)
        view.addSubview(collectionView)
        setContentScrollView(collectionView)
    }
    
    override func configureConstraints() {
        NSLayoutConstraint.activate([
            
            filterView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            filterView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            filterView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            collectionView.topAnchor.constraint(equalTo: filterView.bottomAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    override func configureViewModel() {
        viewModel.success = { [weak self] in
            self?.reloadSurahs()
        }
        viewModel.error = { [weak self] message in
            self?.showDefaultAlert(message: message)
        }
        viewModel.playbackChanged = { [weak self] in
            self?.updatePlayingState()
        }
        filterView.configure(chipTitles: viewModel.chipTitles, selectedChipIndex: viewModel.selectedSortIndex)
        viewModel.getSurahList()
    }
    
    private func reloadSurahs() {
        UIView.performWithoutAnimation {
            collectionView.reloadSections(IndexSet(integer: 0))
        }
    }
    
    private func updatePlayingState() {
        for indexPath in collectionView.indexPathsForVisibleItems {
            guard viewModel.surahs.indices.contains(indexPath.item),
                  let cell = collectionView.cellForItem(at: indexPath) as? SurahCell else { continue }
            let number = viewModel.surahs[indexPath.item].number
            cell.setPlaying(viewModel.isPlaying(surahNumber: number))
        }
    }
    
    @objc private func filterTapped() {
        onFilterTap?()
    }
}
extension QuranController: UICollectionViewDataSource {    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        1
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        viewModel.surahs.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: SurahCell.identifier, for: indexPath) as! SurahCell
        let surah = viewModel.surahs[indexPath.item]
        let isLast = indexPath.item == viewModel.surahs.count - 1
        cell.configure(surah: surah,
                       showSeperator: !isLast,
                       isPlaying: viewModel.isPlaying(surahNumber: surah.number))
        return cell
    }
}

extension QuranController: UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        CGSize(width: collectionView.bounds.width - 40, height: 68)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        UIEdgeInsets(top: 8, left: 20, bottom: 16, right: 20)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        viewModel.toggleAudio(at: indexPath.item)
    }
}
