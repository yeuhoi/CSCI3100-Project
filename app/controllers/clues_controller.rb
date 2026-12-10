class CluesController < ApplicationController
  before_action :require_login

  def create
    @item = Item.where(kind: "lost", status: "notice").find(params[:item_id])
    return head :forbidden if @item.reporter_id == current_user.id

    @clue = @item.clues.build(params.expect(clue: [:body, :photo]).merge(user: current_user))
    if @clue.save
      redirect_to item_path(@item, anchor: "clues"), notice: "Clue posted.", status: :see_other
    else
      render "items/show", status: :unprocessable_entity
    end
  end
end
