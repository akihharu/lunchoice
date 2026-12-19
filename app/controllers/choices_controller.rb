class ChoicesController < ApplicationController
  before_action :authenticate_user!, only: [:create, :index]

  def index
    @choices = current_user.choices.includes(:dish).order(created_at: :desc)

    dish_choice_counts = current_user.choices.joins(:dish).group("dishes.name").count
    
    if dish_choice_counts.present?
      @chart_dish_names = dish_choice_counts.keys
      @chart_counts = dish_choice_counts.values
    else
      @chart_dish_names = []
      @chart_counts = []
    end
  end

  def new
  end
  
  def create
    dish = Dish.find(params[:dish_id])
    @choice = current_user.choices.build(
      dish: dish,
      cuisine_at_choice: dish.cuisine,
      staple_food_at_choice: dish.staple_food,
    )

    if @choice.save
      flash[:notice] = "#{dish.name} を今日のランチに記録しました！"
      redirect_to choices_path
    else
      flash[:alert] = "ランチの記録に失敗しました: #{@choice.errors.full_messages.join(', ')}"
      redirect_back fallback_location: dishes_path
    end
  rescue ActiveRecord::RecordNotFound
    flash[:alert] = "選択された料理が見つかりませんでした。"
    redirect_back fallback_location: dishes_path
  end
end
