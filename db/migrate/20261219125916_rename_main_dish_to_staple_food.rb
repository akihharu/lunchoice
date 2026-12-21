class RenameMainDishToStapleFood < ActiveRecord::Migration[8.0]
  def change
    rename_column :dishes, :main_dish, :staple_food
    rename_column :choices, :main_dish_at_choice, :staple_food_at_choice
  end
end
