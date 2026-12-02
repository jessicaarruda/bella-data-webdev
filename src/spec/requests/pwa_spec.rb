# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'HU05 · Instalar o aplicativo na tela inicial', type: :request do
  describe 'Critério 1: manifesto e service worker válidos para instalação' do
    it 'disponibiliza o manifest.json com identidade da Bella Data e ícones' do
      get pwa_manifest_path(format: :json)

      expect(response).to have_http_status(:ok)
      manifest = response.parsed_body

      expect(manifest['short_name']).to eq('Bella Data')
      expect(manifest['theme_color']).to eq('#493788')
      expect(manifest['start_url']).to eq('/')
      expect(manifest['icons'].pluck('sizes')).to include('192x192', '512x512')
    end

    it 'disponibiliza o service worker mínimo sem armazenar cache offline (LGPD / PA18)' do
      get pwa_service_worker_path

      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq('text/javascript')
      expect(response.body).to include('skipWaiting')
      expect(response.body).not_to include('caches')
    end
  end

  describe 'Critério 2: abertura em modo standalone sem barra do navegador' do
    it 'define display standalone no manifesto' do
      get pwa_manifest_path(format: :json)

      expect(response.parsed_body['display']).to eq('standalone')
    end
  end

  describe 'Critério 3: uso completo pelo navegador sem instalação' do
    it 'renderiza a tela inicial com manifesto vinculado e ações principais' do
      get root_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include('rel="manifest"')
      expect(response.body).to include('Sua clínica sob controle.')
      expect(response.body).to include('Consultar horários')
    end
  end
end
