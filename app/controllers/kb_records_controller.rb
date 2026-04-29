class KbRecordsController < ApplicationController
  before_action :set_kb_record, only: %i[show edit update destroy approve]
  before_action :require_admin!, only: %i[destroy approve]
  allow_unauthenticated_access only: %i[index show]

  def index
    @kb_records = []
    if params[:query].present?
      @kb_records = KbRecord.where(status: "published")
      @kb_records = @kb_records.where("name LIKE ?", "%#{params[:query]}%")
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