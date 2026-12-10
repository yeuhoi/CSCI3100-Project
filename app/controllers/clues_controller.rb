class CluesController < ApplicationController
  before_action :require_login

  def create
    @item = Item.where(kind: "lost").find(params[:item_id])
    return head :forbidden if @item.reporter_id == current_user.id

    attributes = params.expect(clue: [:body, :photo])
    saved = @item.with_lock do
      return redirect_to item_path(@item, anchor: "clues"), alert: "This item has already been recovered.", status: :see_other if @item.status == "recovered"

      @clue = @item.clues.build(attributes.merge(user: current_user))
      @clue.save
    end
    if saved
      redirect_to item_path(@item, anchor: "clues"), notice: "Clue posted.", status: :see_other
    else
      render "items/show", status: :unprocessable_entity
    end
  end
end
