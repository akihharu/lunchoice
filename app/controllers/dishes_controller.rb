class DishesController < ApplicationController

  def index
    cuisine = params[:cuisine]
    staple_food = params[:staple_food]

    if cuisine.present? && staple_food.present?
      @dishes = Dish.where(cuisine: cuisine, staple_food: staple_food)
    else
      @dishes = []
    end
  end
end