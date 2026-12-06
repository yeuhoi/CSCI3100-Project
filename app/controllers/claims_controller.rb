class ClaimsController < ApplicationController
  before_action :require_login
  def index
    @reports = current_user.reports.order(created_at: :desc)
    @claims = current_user.claims.includes(:item).order(created_at: :desc)
    @queue = current_user.facility.items.where(kind: "found").where.not(status: "collected").order(updated_at: :desc) if current_user.facility
  end
end
