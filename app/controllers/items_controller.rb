class ItemsController < ApplicationController
  before_action :require_login, except: [:index, :show]
  before_action :load_item, except: [:index, :new, :create]
  before_action :require_staff, only: [:receive, :collect, :review]
  before_action :require_owner, only: [:edit, :update, :recover]
  rescue_from Item::InvalidAction, ActiveRecord::RecordInvalid do |error|
    redirect_to @item, alert: error.message
  end
  def index
    @items = Item.includes(:facility).order(created_at: :desc)
    desks = Facility.staffed.order(:name).map { |desk| ["#{desk.name} desk", "desk:#{desk.id}"] }
    @browse_places = { "Responsible desks" => desks }.merge(CampusDirectory::PLACES)
    @selected_place = params[:place].presence || ("desk:#{params[:facility_id]}" if params[:facility_id].present?)
    if @selected_place&.start_with?("desk:")
      @items = @items.where(facility_id: @selected_place.delete_prefix("desk:"))
    elsif @selected_place.present?
      term = "%#{Item.sanitize_sql_like(@selected_place)}%"
      location_matches = @items.where("location ILIKE ?", term)
      facility_matches = @items.where(facility_id: Facility.where(name: @selected_place))
      @items = location_matches.or(facility_matches)
      if @selected_place.start_with?("WMY 6/F")
        legacy = @selected_place.delete_prefix("WMY ")
        @items = @items.or(Item.includes(:facility).where(facility: Facility.find_by(name: "WMY Learning Commons"), location: legacy))
      end
    end
    %i[category status].each do |key|
      @items = @items.where(key => params[key]) if params[key].present?
    end
    if params[:q].present?
      term = "%#{Item.sanitize_sql_like(params[:q].strip)}%"
      @items = @items.where("title ILIKE :term OR description ILIKE :term OR location ILIKE :term", term: term)
    end
  end
  def show
  end
  def new
    @item = Item.new(kind: "found")
  end
  def create
    @item = current_user.reports.new(params.require(:item).permit(:title, :category, :location, :description, :photo, :kind, :facility_id))
    return render(:new, status: :unprocessable_entity) unless @item.save
    redirect_to @item, notice: "Report published."
  end
  def edit
  end
  def update
    @item.with_lock do
      raise Item::InvalidAction, "This report can no longer be edited." unless ["notice", "awaiting receipt"].include?(@item.status)
      @item.assign_attributes(params.require(:item).permit(:title, :category, :location, :description, :photo))
      return render(:edit, status: :unprocessable_entity) unless @item.save
    end
    redirect_to @item, notice: "Report updated."
  end
  def recover
    @item.recover!
    redirect_to @item, notice: "Item marked as recovered.", status: :see_other
  end

  def receive
    @item.receive!(params[:holding_location])
    redirect_to @item, notice: "Receipt confirmed."
  end
  def claim
    @item.claim!(current_user, params.require(:claim).permit(:evidence, :contact).to_h)
    redirect_to activity_path, notice: "Your claim was submitted."
  end
  def review
    @item.review!(params[:claim_id], params[:decision], reviewer: current_user)
    redirect_to @item, notice: "Review saved."
  end
  def collect
    @item.collect!(current_user)
    redirect_to @item, notice: "Collection recorded."
  end
  private
  def load_item
    @item = Item.find(params[:id])
  end
  def require_staff
    render("items/forbidden", status: :forbidden) unless current_user.manages?(@item)
  end
  def require_owner
    render("items/forbidden", status: :forbidden) unless current_user.id == @item.reporter_id
  end
end
