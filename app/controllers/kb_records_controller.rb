class KbRecordsController < ApplicationController
  before_action :set_kb_record, only: %i[show edit update destroy approve]
  before_action :require_admin!, only: %i[destroy approve]
  allow_unauthenticated_access only: %i[index show]

  def index
    @kb_records = []
    if params[:query].present?
      keywords = extract_keywords(params[:query])

      if keywords.any?
        conditions = keywords.map { "name LIKE ?" }.join(" OR ")
        values = keywords.map { |kw| "%#{kw}%" }

        score_sql = keywords.map { "CASE WHEN name LIKE ? THEN 1 ELSE 0 END" }.join(" + ")
        score_values = keywords.map { |kw| "%#{kw}%" }

        @kb_records = KbRecord
          .where(status: "published")
          .where(conditions, *values)
          .select("kb_records.*, (#{score_sql}) AS match_score")
          .order("match_score DESC")
          .limit(20)
      else
        # All words were stop words — fall back to raw LIKE on the full query
        @kb_records = KbRecord
          .where(status: "published")
          .where("name LIKE ?", "%#{params[:query].strip}%")
          .limit(20)
      end
    end
  end

  def show
  end

  def new
    @kb_record = KbRecord.new(status: "draft")
  end

  def create
    @kb_record = KbRecord.new(kb_record_params)
    @kb_record.user = Current.user
    @kb_record.status = resolve_status
    if @kb_record.save
      redirect_to @kb_record, notice: "Record saved."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    @kb_record.status = resolve_status
    @kb_record.featured_image.purge if params[:remove_featured_image] == "1"
    if @kb_record.update(kb_record_params)
      redirect_to @kb_record, notice: "Record updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @kb_record.destroy
    redirect_to kb_records_path, notice: "Record deleted."
  end

  def approve
    @kb_record.update!(status: "published")
    redirect_to profile_path, notice: "\"#{@kb_record.name}\" approved and published."
  end

  private

  def extract_keywords(query)
    stop_words = %w[
      how to a an the is are was were be been being
      have has had do does did will would could should
      may might shall can i we you they he she it
      what when where why which who make create get
      in on at of for with about and or but
    ]

    query
      .downcase
      .split(/\W+/)
      .reject { |w| stop_words.include?(w) || w.length < 2 }
  end

  def resolve_status
    if params[:commit] == "draft"
      "draft"
    elsif Current.user.admin?
      "published"
    else
      "pending"
    end
  end

  def kb_record_params
    params.expect(kb_record: [:name, :description, :featured_image])
  end

  def set_kb_record
    @kb_record = KbRecord.find(params[:id])
  end
end