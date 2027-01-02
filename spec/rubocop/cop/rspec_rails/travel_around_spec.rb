# frozen_string_literal: true

RSpec.describe RuboCop::Cop::RSpecRails::TravelAround do
  context 'with `freeze_time` in `before`' do
    it 'registers no offense' do
      expect_no_offenses(<<~RUBY)
        before { freeze_time }
      RUBY
    end
  end

  context 'with `freeze_time` in `around(:all)`' do
    it 'registers no offense' do
      expect_no_offenses(<<~RUBY)
        around(:all) do |example|
          freeze_time do
            example.run
          end
        end
      RUBY
    end
  end

  context 'with `freeze_time` in `around(:suite)`' do
    it 'registers no offense' do
      expect_no_offenses(<<~RUBY)
        around(:suite) do |example|
          freeze_time do
            example.run
          end
        end
      RUBY
    end
  end

  context 'with another step in `freeze_time`' do
    it 'registers no offense' do
      expect_no_offenses(<<~RUBY)
        around do |example|
          freeze_time do
            do_some_preparation
            example.run
          end
        end
      RUBY
    end
  end

  context 'with `freeze_time` in `around`' do
    it 'registers offense' do
      expect_offense(<<~RUBY)
        around do |example|
          freeze_time do
          ^^^^^^^^^^^^^^ Prefer to travel in `before` rather than `around`.
            example.run
          end
        end
      RUBY

      expect_correction(<<~RUBY)
        before { freeze_time }

        around do |example|
          example.run
        end
      RUBY
    end
  end

  context 'with `freeze_time` in `around` using another receiver' do
    it 'registers no offense' do
      expect_no_offenses(<<~RUBY)
        around do |example|
          other = example
          freeze_time do
            other.run
          end
        end
      RUBY
    end
  end

  context 'with `freeze_time` in `around` using another block pass' do
    it 'registers no offense' do
      expect_no_offenses(<<~RUBY)
        around do |example|
          other = proc {}
          freeze_time(&other)
        end
      RUBY
    end
  end

  context 'with `freeze_time` nested in another block in `around`' do
    it 'registers no offense' do
      expect_no_offenses(<<~RUBY)
        around do |example|
          [1].each do
            freeze_time do
              example.run
            end
          end
        end
      RUBY
    end
  end

  context 'with `freeze_time` in `around` without a block argument' do
    it 'registers no offense' do
      expect_no_offenses(<<~RUBY)
        around do
          example = double
          freeze_time do
            example.run
          end
        end
      RUBY
    end
  end

  context 'with `freeze_time` matching a custom around block argument' do
    it 'registers offense' do
      expect_offense(<<~RUBY)
        around do |test_case|
          freeze_time do
          ^^^^^^^^^^^^^^ Prefer to travel in `before` rather than `around`.
            test_case.run
          end
        end
      RUBY

      expect_correction(<<~RUBY)
        before { freeze_time }

        around do |test_case|
          test_case.run
        end
      RUBY
    end
  end

  context 'with `freeze_time` with `&example` in `around`' do
    it 'registers offense' do
      expect_offense(<<~RUBY)
        around do |example|
          freeze_time(&example)
          ^^^^^^^^^^^^^^^^^^^^^ Prefer to travel in `before` rather than `around`.
        end
      RUBY

      expect_correction(<<~RUBY)
        before { freeze_time }

        around do |example|
          example.run
        end
      RUBY
    end
  end

  context 'with `freeze_time` with `&example` not in `around`' do
    it 'registers no offense' do
      expect_no_offenses(<<~RUBY)
        examples.each do |example|
          freeze_time(&example)
        end
      RUBY
    end
  end

  context 'with `freeze_time` in `around(:each)`' do
    it 'registers offense' do
      expect_offense(<<~RUBY)
        around(:each) do |example|
          freeze_time do
          ^^^^^^^^^^^^^^ Prefer to travel in `before` rather than `around`.
            example.run
          end
        end
      RUBY

      expect_correction(<<~RUBY)
        before { freeze_time }

        around(:each) do |example|
          example.run
        end
      RUBY
    end
  end

  context 'with `freeze_time` and another node in `around`' do
    it 'registers offense' do
      expect_offense(<<~RUBY)
        around do |example|
          foo

          freeze_time do
          ^^^^^^^^^^^^^^ Prefer to travel in `before` rather than `around`.
            example.run
          end
        end
      RUBY

      expect_correction(<<~RUBY)
        before { freeze_time }

        around do |example|
          foo

          example.run
        end
      RUBY
    end
  end

  context 'with `freeze_time` with `&example` and another node in `around`' do
    it 'registers offense' do
      expect_offense(<<~RUBY)
        around do |example|
          foo

          freeze_time(&example)
          ^^^^^^^^^^^^^^^^^^^^^ Prefer to travel in `before` rather than `around`.
        end
      RUBY

      expect_correction(<<~RUBY)
        before { freeze_time }

        around do |example|
          foo

          example.run
        end
      RUBY
    end
  end

  context 'with `travel` in `around`' do
    it 'registers offense' do
      expect_offense(<<~RUBY)
        around do |example|
          travel(duration) do
          ^^^^^^^^^^^^^^^^^^^ Prefer to travel in `before` rather than `around`.
            example.run
          end
        end
      RUBY

      expect_correction(<<~RUBY)
        before { travel(duration) }

        around do |example|
          example.run
        end
      RUBY
    end
  end

  context 'with `travel_to` in `around`' do
    it 'registers offense' do
      expect_offense(<<~RUBY)
        around do |example|
          travel_to(time) do
          ^^^^^^^^^^^^^^^^^^ Prefer to travel in `before` rather than `around`.
            example.run
          end
        end
      RUBY

      expect_correction(<<~RUBY)
        before { travel_to(time) }

        around do |example|
          example.run
        end
      RUBY
    end
  end

  context 'with `freeze_time` in an indented `around`' do
    it 'registers offense and preserves indentation' do
      expect_offense(<<~RUBY)
        describe Foo do
          context 'when bar' do
            around do |example|
              freeze_time do
              ^^^^^^^^^^^^^^ Prefer to travel in `before` rather than `around`.
                example.run
              end
            end
          end
        end
      RUBY

      expect_correction(<<~RUBY)
        describe Foo do
          context 'when bar' do
            before { freeze_time }

            around do |example|
              example.run
            end
          end
        end
      RUBY
    end
  end

  context 'with `freeze_time` with `&example` in an indented `around`' do
    it 'registers offense and preserves indentation' do
      expect_offense(<<~RUBY)
        describe Foo do
          context 'when bar' do
            around do |example|
              freeze_time(&example)
              ^^^^^^^^^^^^^^^^^^^^^ Prefer to travel in `before` rather than `around`.
            end
          end
        end
      RUBY

      expect_correction(<<~RUBY)
        describe Foo do
          context 'when bar' do
            before { freeze_time }

            around do |example|
              example.run
            end
          end
        end
      RUBY
    end
  end

  context 'with `freeze_time` in `config.around`' do
    it 'registers offense and keeps the receiver' do
      expect_offense(<<~RUBY)
        RSpec.configure do |config|
          config.around do |example|
            freeze_time do
            ^^^^^^^^^^^^^^ Prefer to travel in `before` rather than `around`.
              example.run
            end
          end
        end
      RUBY

      expect_correction(<<~RUBY)
        RSpec.configure do |config|
          config.before { freeze_time }

          config.around do |example|
            example.run
          end
        end
      RUBY
    end
  end

  context 'with `freeze_time` with `&example` in `config.around`' do
    it 'registers offense and keeps the receiver' do
      expect_offense(<<~RUBY)
        RSpec.configure do |config|
          config.around { |example| freeze_time(&example) }
                                    ^^^^^^^^^^^^^^^^^^^^^ Prefer to travel in `before` rather than `around`.
        end
      RUBY

      expect_correction(<<~RUBY)
        RSpec.configure do |config|
          config.before { freeze_time }

          config.around { |example| example.run }
        end
      RUBY
    end
  end
end
