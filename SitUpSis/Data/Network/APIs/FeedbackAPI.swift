//
//  FeedbackAPI.swift
//  SitUpSis
//
//  Created by Daniyar Kurmanbayev on 2023-10-09.
//

import Foundation
import RxSwift
import RxCocoa

protocol FeedbackAPI: AnyObject {
    func sendFeedback(dto: SendFeedbackRequestDTO) -> Single<Void>
}

final class FeedbackAPIImpl: FeedbackAPI {
    private let encoder = JSONEncoder()
    private let queue = DispatchQueue(label: "situpsis.feedback.queue")
    private lazy var feedbackFileURL: URL = {
        let base = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSTemporaryDirectory())
        return base.appendingPathComponent("situpsis-feedback.jsonl")
    }()

    func sendFeedback(dto: SendFeedbackRequestDTO) -> Single<Void> {
        .create { [weak self] single in
            guard let self else {
                single(.error(NetworkError.error("Feedback API deallocated")))
                return Disposables.create()
            }

            self.queue.async {
                do {
                    var payload = dto
                    payload.createdAt = Date()
                    let data = try self.encoder.encode(payload)
                    let lineBreak = Data([0x0A])
                    let writeData = data + lineBreak

                    if FileManager.default.fileExists(atPath: self.feedbackFileURL.path) {
                        let handle = try FileHandle(forWritingTo: self.feedbackFileURL)
                        defer { try? handle.close() }
                        try handle.seekToEnd()
                        handle.write(writeData)
                    } else {
                        try writeData.write(to: self.feedbackFileURL, options: .atomic)
                    }

                    single(.success(()))
                } catch {
                    single(.error(NetworkError.error("Failed to store feedback locally: \(error.localizedDescription)")))
                }
            }

            return Disposables.create()
        }
    }
}
