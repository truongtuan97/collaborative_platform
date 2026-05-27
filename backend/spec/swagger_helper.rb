RSpec.configure do |config|
  # Thư mục chứa file swagger YAML
  config.swagger_root = Rails.root.join('swagger').to_s

  # Khai báo các specs
  config.swagger_docs = {
    'v1/swagger.yaml' => {
      openapi: '3.0.1',
      info: {
        title: 'Collaborative Platform API',
        version: 'v1'
      },
      paths: {},
      servers: [
        {
          url: 'http://localhost:3000'
        }
      ]
    }
  }

  # Định dạng output (chỉ cần :yaml)
  config.swagger_format = :yaml
end
