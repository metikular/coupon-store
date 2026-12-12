# frozen_string_literal: true

require "rails_helper"

RSpec.describe "solid_queue recurring schedule" do
  %w[production development].each do |env|
    context "in #{env}" do
      subject(:configuration) do
        SolidQueue::Configuration.new(
          config_file: Rails.root.join("config/queue.yml"),
          recurring_schedule_file: Rails.root.join("config/recurring.yml")
        )
      end

      before do
        allow(Rails).to receive(:env).and_return(ActiveSupport::EnvironmentInquirer.new(env))
      end

      it "is valid and starts a scheduler" do
        expect(configuration).to be_valid
        expect(configuration.configured_processes.map(&:kind)).to include(:scheduler)
      end

      it "schedules ExpirationNotifierJob daily at 09:00" do
        scheduler = configuration.configured_processes.find { |process| process.kind == :scheduler }
        tasks = scheduler.attributes[:recurring_tasks]

        expect(tasks.map(&:key)).to eq(["expiration_notifier_job"])
        expect(tasks.first).to have_attributes(
          class_name: "ExpirationNotifierJob",
          arguments: [],
          schedule: "0 9 * * *"
        )
        expect(tasks.first).to be_valid
      end
    end
  end
end
