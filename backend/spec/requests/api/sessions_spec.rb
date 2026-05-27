require 'rails_helper'
require 'swagger_helper'

RSpec.describe Api::SessionsController, type: :request do
  describe 'POST /api/sessions' do
    let!(:user) { create(:user, email: 'test@example.com', password: 'password123') }

    context 'with valid credentials' do
      it 'return user and token' do
        post '/api/sessions', params: {
          email: 'test@example.com',
          password: 'password123'
        }

        expect(response).to have_http_status(201)
        json_response = JSON.parse(response.body)
        expect(json_response['token']).to be_present
        expect(json_response['user']['email']).to eq('test@example.com')
      end
    end

    context 'with invalid credentials' do
      it 'returns error' do
        post '/api/sessions', params: {
          email: 'test@example.com',
          password: 'wrong_password'
        }

        expect(response).to have_http_status(401)
        expect(JSON.parse(response.body)['error']).to include('Invalid')
      end
    end
  end

  path '/api/sessions' do
    post 'Login' do
      consumes 'application/json'
      parameter name: :credentials, in: :body, schema: {
        type: :object,
        properties: {
          email: { type: :string },
          password: { type: :string }
        },
        required: [ 'email', 'password' ]
      }

      response '201', 'User logged in successfully' do
        let(:credentials) do
          # Tạo user trước khi login
          User.create!(email: 'test@example.com', password: 'password123')
          { email: 'test@example.com', password: 'password123' }
        end

        schema type: :object, properties: {
          user: { type: :object },
          token: { type: :string }
        }

        run_test!
      end
    end
  end
end
