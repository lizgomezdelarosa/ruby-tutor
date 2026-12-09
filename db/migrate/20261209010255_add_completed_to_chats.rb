class AddCompletedToChats < ActiveRecord::Migration[8.1]
  def change
    add_column :chats, :completed, :boolean, default: false
  end
end
