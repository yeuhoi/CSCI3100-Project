class ClaimsController < ApplicationController
  before_action :require_login
  def index
    @reports = current_user.reports.order(created_at: :desc)
    @claims = current_user.claims.includes(:item).order(created_at: :desc)
    if current_user.facility
      found = current_user.facility.items.where(kind: "found").order(updated_at: :desc)
      @collections = found.where(status: "collected").includes(:collected_by)
      @ready = found.where(status: "claim-pending", id: Claim.where(status: "approved").select(:item_id))
      @queue = found.where.not(status: "collected").where.not(id: @ready.reselect(:id))
    end
  end
end
