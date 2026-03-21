import Foundation
import SwiftData
import os.log

// MARK: - Reading Data Seeding Service

final class ReadingDataSeedingService {
    private let modelContext: ModelContext
    private let logger = Logger(subsystem: "com.englishgym", category: "ReadingSeeding")

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    /// Gọi trong App.init() hoặc Scene onAppear
    func seedIfNeeded() {
        let files = ["Reading_Astronomy", "Reading_History", "Reading_Technology"]

        for file in files {
            guard let url = Bundle.main.url(forResource: file, withExtension: "json"),
                  let data = try? Data(contentsOf: url) else {
                logger.warning("Không tìm thấy file \(file).json")
                continue
            }

            do {
                let decoder = JSONDecoder()
                let dto = try decoder.decode(ReadingCategoryDTO.self, from: data)
                upsert(dto)
            } catch {
                logger.error("Lỗi parse JSON \(file): \(error.localizedDescription)")
            }
        }
    }

    private func upsert(_ dto: ReadingCategoryDTO) {
        // Kiểm tra xem category đã tồn tại chưa (idempotent)
        let predicate = #Predicate<ReadingCategory> { $0.id == dto.category.id }
        let descriptor = FetchDescriptor<ReadingCategory>(predicate: predicate)

        do {
            let existing = try modelContext.fetch(descriptor)
            if !existing.isEmpty {
                logger.info("Category \(dto.category.id) đã tồn tại, bỏ qua seeding")
                return
            }
        } catch {
            logger.error("Lỗi kiểm tra category: \(error.localizedDescription)")
        }

        // Tạo category mới
        let category = ReadingCategory(
            id: dto.category.id,
            title: dto.category.title,
            subtitle: dto.category.subtitle,
            iconName: dto.category.iconName,
            colorHex: dto.category.colorHex,
            displayOrder: dto.category.displayOrder
        )

        // Insert articles
        for articleDTO in dto.articles {
            let article = ReadingArticle(
                id: articleDTO.id,
                title: articleDTO.title,
                teaser: articleDTO.teaser,
                difficultyLevel: articleDTO.difficultyLevel,
                estimatedMinutes: articleDTO.estimatedMinutes,
                coverImageName: articleDTO.coverImageName
            )
            article.category = category

            // Insert paragraphs
            for paraDTO in articleDTO.paragraphs {
                let paragraph = ReadingParagraph(
                    id: paraDTO.id,
                    sequenceIndex: paraDTO.sequenceIndex,
                    body: paraDTO.body
                )
                paragraph.article = article
                article.paragraphs.append(paragraph)
            }

            // Insert tasks
            let tasksDTO = articleDTO.tasks

            // Scanning task
            if let scanDTO = tasksDTO.scanning {
                let task = ReadingTask.scanning(
                    id: scanDTO.id,
                    paragraphID: scanDTO.paragraphID,
                    question: scanDTO.questionText,
                    correctAnswer: scanDTO.correctAnswer,
                    explanation: scanDTO.explanation,
                    vietnameseExplanation: scanDTO.vietnameseExplanation
                )
                task.article = article
                article.tasks.append(task)
            }

            // Skimming tasks
            if let skimDTOs = tasksDTO.skimming {
                for skimDTO in skimDTOs {
                    let task = ReadingTask.skimming(
                        id: skimDTO.id,
                        paragraphID: skimDTO.paragraphID,
                        correctHeading: skimDTO.correctHeading,
                        distractorHeadings: skimDTO.distractorHeadings,
                        vietnameseHint: skimDTO.vietnameseHint
                    )
                    task.article = article
                    article.tasks.append(task)
                }
            }

            // Reference task
            if let refDTO = tasksDTO.reference {
                let task = ReadingTask.reference(
                    id: refDTO.id,
                    paragraphID: refDTO.paragraphID,
                    pronoun: refDTO.highlightedPronoun,
                    optionA: refDTO.optionA,
                    optionB: refDTO.optionB,
                    optionC: refDTO.optionC,
                    correctOption: refDTO.correctOption,
                    explanation: refDTO.explanation,
                    vietnameseExplanation: refDTO.vietnameseExplanation
                )
                task.article = article
                article.tasks.append(task)
            }

            // Comprehension tasks
            if let compDTOs = tasksDTO.comprehension {
                for compDTO in compDTOs {
                    let task = ReadingTask.comprehension(
                        id: compDTO.id,
                        paragraphID: compDTO.paragraphID,
                        statement: compDTO.statement,
                        correctVerdict: compDTO.correctVerdict,
                        explanation: compDTO.explanation,
                        vietnameseExplanation: compDTO.vietnameseExplanation
                    )
                    task.article = article
                    article.tasks.append(task)
                }
            }

            category.articles.append(article)
        }

        // Insert category
        modelContext.insert(category)

        do {
            try modelContext.save()
            logger.info("Seeding thành công: \(dto.category.title)")
        } catch {
            logger.error("Lỗi lưu context: \(error.localizedDescription)")
        }
    }
}

// MARK: - JSON DTOs

struct ReadingCategoryDTO: Codable {
    let category: CategoryInfoDTO
    let articles: [ReadingArticleDTO]
}

struct CategoryInfoDTO: Codable {
    let id: String
    let title: String
    let subtitle: String
    let iconName: String
    let colorHex: String
    let displayOrder: Int
}

struct ReadingArticleDTO: Codable {
    let id: String
    let title: String
    let teaser: String
    let difficultyLevel: Int
    let estimatedMinutes: Int
    let coverImageName: String
    let paragraphs: [ParagraphDTO]
    let tasks: TasksDTO
}

struct ParagraphDTO: Codable {
    let id: String
    let sequenceIndex: Int
    let body: String
}

struct TasksDTO: Codable {
    let scanning: ScanningTaskDTO?
    let skimming: [SkimmingTaskDTO]?
    let reference: ReferenceTaskDTO?
    let comprehension: [ComprehensionTaskDTO]?
}

struct ScanningTaskDTO: Codable {
    let id: String
    let paragraphID: String
    let questionText: String
    let correctAnswer: String
    let explanation: String
    let vietnameseExplanation: String
}

struct SkimmingTaskDTO: Codable {
    let id: String
    let paragraphID: String
    let correctHeading: String
    let distractorHeadings: [String]
    let vietnameseHint: String
}

struct ReferenceTaskDTO: Codable {
    let id: String
    let paragraphID: String
    let highlightedPronoun: String
    let optionA: String
    let optionB: String
    let optionC: String
    let correctOption: String
    let explanation: String
    let vietnameseExplanation: String
}

struct ComprehensionTaskDTO: Codable {
    let id: String
    let paragraphID: String
    let statement: String
    let correctVerdict: String
    let explanation: String
    let vietnameseExplanation: String
}
