class RenameCuisinAtChoiceToCuisineAtChoiceInChoices < ActiveRecord::Migration[8.0]
  def change
    rename_column :choices, :cuisin_at_choice, :cuisine_at_choice
  end
end
