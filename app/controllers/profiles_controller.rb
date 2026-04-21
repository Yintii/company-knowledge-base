class ProfilesController < ApplicationController
  before_action :require_authentication

  def show
    @drafts = Current.user.kb_records.draft
    @published = Current.user.kb_records.published
  end
end