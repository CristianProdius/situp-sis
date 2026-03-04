//
//  FirestoreClient.swift
//  SitUpSis
//
//  Created by Daniyar Kurmanbayev on 2023-10-09.
//

import Foundation
import RxSwift
import RxCocoa
import Moya

typealias FirestoreDocumentID = String

final class FirestoreClient<Endpoint: FirestoreEndpoint> {
    func request<Response>(_ endpoint: Endpoint) -> Single<Response> {
        switch endpoint.method {
        case let .create(dto): return create(endpoint: endpoint, dto: dto)
        }
    }
    
    private func create<Response>(endpoint: FirestoreEndpoint, dto: FirestoreCodable) -> Single<Response> {
        return .create { [weak self] single in
            guard let self else {
                single(.error(NetworkError.error("Firestore client was deallocated")))
                return Disposables.create()
            }

            do {
                let base = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
                    ?? URL(fileURLWithPath: NSTemporaryDirectory())
                let collectionURL = base.appendingPathComponent("\(endpoint.collectionName).jsonl")
                let documentId = UUID().uuidString
                var json = try dto.encodeToJSON()
                json["id"] = documentId
                let data = try JSONSerialization.data(withJSONObject: json, options: [])
                let lineBreak = Data([0x0A])
                let writeData = data + lineBreak

                if FileManager.default.fileExists(atPath: collectionURL.path) {
                    let handle = try FileHandle(forWritingTo: collectionURL)
                    defer { try? handle.close() }
                    try handle.seekToEnd()
                    handle.write(writeData)
                } else {
                    try writeData.write(to: collectionURL, options: .atomic)
                }

                if let casted = documentId as? Response {
                    single(.success(casted))
                } else if let unit = () as? Response {
                    single(.success(unit))
                } else {
                    single(.error(NetworkError.error("Unable to map response type")))
                }
            } catch {
                single(.error(error))
            }

            return Disposables.create()
        }
    }
}
