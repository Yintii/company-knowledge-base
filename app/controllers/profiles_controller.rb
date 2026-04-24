class ProfilesController < ApplicationController
  before_action :require_authentication

  def show
    @drafts    = Current.user.kb_records.draft
    @published = Current.user.kb_records.published
    @pending   = Current.user.kb_records.pending

    if Current.user.admin?
      @approval_queue = KbRecord.pending.includes(:user).order(created_at: :asc)
    end
  end
end