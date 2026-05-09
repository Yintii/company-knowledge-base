class KbRecord < ApplicationRecord
    enum :status, { draft: "draft", published: "published", pending: "pending" }
    enum :kb_type, { article: "article", standardized: "standardized" }
    has_one_attached :featured_image
    has_one_attached :document
    has_rich_text :description
    validates :name, presence: true
    belongs_to :user
    validates :user, presence: true

    def self.search_by_keywords(keywords)
    conditions = keywords.map { "name LIKE ?" }.join(" OR ")
    values = keywords.map { |kw| "%#{kw}%" }

    score_sql = sanitize_sql_array(
      [keywords.map { "CASE WHEN name LIKE ? THEN 1 ELSE 0 END" }.join(" + "), *values]
    )

    where(status: "published")
      .where(conditions, *values)
      .select(Arel.sql("kb_records.*, (#{score_sql}) AS match_score"))
      .order(Arel.sql("match_score DESC"))
      .limit(20)
    end
end