defmodule ArcoLive.Storybook.FeedbackIndex do
  use PhoenixStorybook.Index

  def folder_name, do: "反馈"
  def folder_open?, do: true
  def folder_index, do: 5
end
