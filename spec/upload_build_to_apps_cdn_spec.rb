# frozen_string_literal: true

require_relative 'spec_helper'
require 'webmock/rspec'

describe Fastlane::Actions::UploadBuildToAppsCdnAction do
  let(:test_site_id) { '12345678' }
  let(:api_url) { "https://public-api.wordpress.com/rest/v1.1/sites/#{test_site_id}/media/new" }
  let(:test_api_token) { 'test_api_token' }
  let(:test_product) { 'WordPress.com Studio' }
  let(:test_build_type) { 'Beta' }
  let(:test_visibility) { :internal }
  let(:test_platform) { 'Mac - Any' }
  let(:test_version) { '20.0' }
  let(:test_build_number) { '42' }
  let(:test_media_id) { '987654' }
  let(:test_media_url) { 'https://example.com/uploads/app.zip' }
  let(:test_post_id) { '12345' }
  let(:test_post_url) { 'https://example.com/?p=12345' }
  let(:test_date) { '2023-06-15T12:00:00Z' }
  let(:test_mime_type) { 'application/zip' }
  let(:test_filename) { 'test_app.zip' }
  let(:test_file_content) { 'test app binary' }
  let(:test_sha) { 'badc0ffeebadf00d' }
  let(:test_ed_signature) { Base64.strict_encode64('s' * 64) }
  let(:test_boundary) { '----WebKitFormBoundarydabad0001234dabad000' }
  let(:stub_success_response) do
    {
      media: [
        {
          ID: test_media_id,
          URL: test_media_url,
          date: test_date,
          mime_type: test_mime_type,
          file: test_filename,
          post_ID: test_post_id
        },
      ]
    }.to_json
  end

  before do
    allow(SecureRandom).to receive(:hex).with(10).and_return('dabad0001234dabad000')
  end

  # Helper method to build the expected multipart form data part
  def expected_form_part(name:, value:, filename: nil)
    lines = ["--#{test_boundary}"]
    if filename
      lines << "Content-Disposition: form-data; name=\"#{name}\"; filename=\"#{filename}\""
      lines << 'Content-Type: application/octet-stream'
    else
      lines << "Content-Disposition: form-data; name=\"#{name}\""
    end
    lines << ''
    lines << value
    lines << "--#{test_boundary}"
    lines.join("\r\n")
  end

  describe 'uploading a build with valid parameters' do
    it 'successfully uploads the build and returns the media details' do
      with_tmp_file(named: test_filename, content: test_file_content) do |file_path|
        # Stub the WordPress.com API request
        stub_request(:post, api_url)
          .to_return(
            status: 200,
            body: stub_success_response,
            headers: { 'Content-Type' => 'application/json' }
          )

        # Run the action
        result = run_described_fastlane_action(
          site_id: test_site_id,
          api_token: test_api_token,
          product: test_product,
          build_type: test_build_type,
          visibility: test_visibility,
          platform: test_platform,
          version: test_version,
          build_number: test_build_number,
          file_path: file_path
        )

        # Verify the result
        expect(result).to be_a(Hash)
        expect(result[:post_id]).to eq(test_post_id)
        expect(result[:post_url]).to eq(test_post_url)
        expect(result[:media_id]).to eq(test_media_id)
        expect(result[:media_url]).to eq(test_media_url)
        expect(result[:mime_type]).to eq(test_mime_type)

        # Verify the shared values
        expect(Fastlane::Actions.lane_context[Fastlane::Actions::SharedValues::APPS_CDN_UPLOADED_FILE_URL]).to eq(test_media_url)
        expect(Fastlane::Actions.lane_context[Fastlane::Actions::SharedValues::APPS_CDN_UPLOADED_FILE_ID]).to eq(test_media_id)
        expect(Fastlane::Actions.lane_context[Fastlane::Actions::SharedValues::APPS_CDN_UPLOADED_POST_ID]).to eq(test_post_id)
        expect(Fastlane::Actions.lane_context[Fastlane::Actions::SharedValues::APPS_CDN_UPLOADED_POST_URL]).to eq(test_post_url)

        # Verify that the request was made with the correct parameters
        expect(WebMock).to(
          have_requested(:post, api_url).with do |req|
            # Check that the request contains the expected headers
            expect(req.headers['Content-Type']).to include('multipart/form-data')
            expect(req.headers['Authorization']).to eq("Bearer #{test_api_token}")

            # Verify the media file is included with proper attributes
            expect(req.body).to include(expected_form_part(name: 'media[]', value: test_file_content, filename: test_filename))

            # Verify each parameter has the correct value
            {
              'product' => test_product,
              'build_type' => test_build_type,
              'visibility' => 'Internal', # Capitalized from :internal
              'platform' => test_platform,
              'resource_type' => 'Build', # RESOURCE_TYPE constant
              'version' => test_version,
              'build_number' => test_build_number,
              'install_type' => 'Full Install'
            }.each do |name, value|
              expect(req.body).to include(expected_form_part(name: name, value: value))
            end

            expect(req.body).not_to include('name="ed_signature"')
            true
          end
        )
      end
    end

    it 'successfully uploads the build with more optional parameters' do
      with_tmp_file(named: test_filename, content: test_file_content) do |file_path|
        # Stub the WordPress.com API request
        stub_request(:post, api_url)
          .to_return(
            status: 200,
            body: stub_success_response,
            headers: { 'Content-Type' => 'application/json' }
          )

        # Run the action with external visibility and error_on_duplicate
        result = run_described_fastlane_action(
          site_id: test_site_id,
          api_token: test_api_token,
          product: test_product,
          build_type: test_build_type,
          install_type: 'Update',
          visibility: :external,
          platform: test_platform,
          version: test_version,
          build_number: test_build_number,
          file_path: file_path,
          sha: test_sha,
          ed_signature: test_ed_signature,
          error_on_duplicate: true
        )

        # Verify the result
        expect(result).to be_a(Hash)
        expect(result[:post_id]).to eq(test_post_id)
        expect(result[:post_url]).to eq(test_post_url)
        expect(result[:media_id]).to eq(test_media_id)
        expect(result[:media_url]).to eq(test_media_url)
        expect(result[:mime_type]).to eq(test_mime_type)

        # Verify that the request was made with the correct parameters
        expect(WebMock).to(
          have_requested(:post, api_url).with do |req|
            # Check that the visibility is set to External
            expect(req.body).to include(expected_form_part(name: 'visibility', value: 'External'))
            expect(req.body).to include(expected_form_part(name: 'install_type', value: 'Update'))
            expect(req.body).to include(expected_form_part(name: 'sha', value: test_sha))
            expect(req.body).to include(expected_form_part(name: 'ed_signature', value: test_ed_signature))
            true
          end
        )
      end
    end

    it 'uploads release notes containing non-ASCII characters' do
      release_notes = '<p>⌘Q closes the window — “Quit Completely” really quits.</p>'
      with_tmp_file(named: test_filename, content: test_file_content) do |file_path|
        stub_request(:post, api_url)
          .to_return(
            status: 200,
            body: stub_success_response,
            headers: { 'Content-Type' => 'application/json' }
          )

        run_described_fastlane_action(
          site_id: test_site_id,
          api_token: test_api_token,
          product: test_product,
          build_type: test_build_type,
          visibility: test_visibility,
          platform: test_platform,
          version: test_version,
          file_path: file_path,
          release_notes: release_notes
        )

        expect(WebMock).to(
          have_requested(:post, api_url).with do |req|
            # The body is raw bytes; compare bytes so the UTF-8 notes arrive unchanged.
            expect(req.body.b).to include(expected_form_part(name: 'release_notes', value: release_notes).b)
            true
          end
        )
      end
    end

    it 'handles API validation errors properly' do
      with_tmp_file(named: test_filename, content: test_file_content) do |file_path|
        # Stub the WordPress.com API request to return a validation error
        stub_request(:post, api_url)
          .to_return(
            status: 400,
            body: {
              errors: [
                {
                  file: 'test.txt',
                  error: 'validation_error',
                  message: 'A build with this data already exists, and you configured this request to error if a duplicate is found.'
                },
              ]
            }.to_json,
            headers: { 'Content-Type' => 'application/json' }
          )

        # Run the action and expect it to raise an error
        expect do
          run_described_fastlane_action(
            site_id: test_site_id,
            api_token: test_api_token,
            product: test_product,
            build_type: test_build_type,
            visibility: test_visibility,
            platform: test_platform,
            version: test_version,
            build_number: test_build_number,
            file_path: file_path,
            error_on_duplicate: true
          )
        end.to raise_error(FastlaneCore::Interface::FastlaneError, 'Upload to Apps CDN failed')
      end
    end

    it 'handles non-JSON API errors properly' do
      with_tmp_file(named: test_filename, content: test_file_content) do |file_path|
        # Stub the WordPress.com API request to return a non-JSON error
        stub_request(:post, api_url)
          .to_return(
            status: 500,
            body: 'Internal Server Error',
            headers: { 'Content-Type' => 'text/plain' }
          )

        # Run the action and expect it to raise an error
        expect do
          run_described_fastlane_action(
            site_id: test_site_id,
            api_token: test_api_token,
            product: test_product,
            build_type: test_build_type,
            visibility: test_visibility,
            platform: test_platform,
            version: test_version,
            build_number: test_build_number,
            file_path: file_path
          )
        end.to raise_error(FastlaneCore::Interface::FastlaneError, 'Upload to Apps CDN failed')
      end
    end

    it 'does not include sha if it is not provided' do
      with_tmp_file(named: test_filename, content: test_file_content) do |file_path|
        stub_request(:post, api_url)
          .to_return(
            status: 200,
            body: stub_success_response,
            headers: { 'Content-Type' => 'application/json' }
          )

        run_described_fastlane_action(
          site_id: test_site_id,
          api_token: test_api_token,
          product: test_product,
          build_type: test_build_type,
          visibility: test_visibility,
          platform: test_platform,
          version: test_version,
          build_number: test_build_number,
          file_path: file_path
        )

        expect(WebMock).to(
          have_requested(:post, api_url).with do |req|
            # Verify the media file is included with proper attributes
            expect(req.body).to include(expected_form_part(name: 'media[]', value: test_file_content, filename: test_filename))

            # Verify each parameter has the correct value
            {
              'product' => test_product,
              'build_type' => test_build_type,
              'visibility' => 'Internal', # Capitalized from :internal
              'platform' => test_platform,
              'resource_type' => 'Build', # RESOURCE_TYPE constant
              'version' => test_version,
              'build_number' => test_build_number,
              'install_type' => 'Full Install'
            }.each do |name, value|
              expect(req.body).to include(expected_form_part(name: name, value: value))
            end

            expect(req.body).not_to match(/Content-Disposition: form-data; name="sha"/)
            true
          end
        )
      end
    end
  end

  describe 'parameter validation' do
    ['', 'invalid-base64', Base64.strict_encode64('s' * 63), Base64.strict_encode64('s' * 65), "#{Base64.strict_encode64('s' * 64)}\n", "#{'A' * 85}B=="].each do |signature|
      it "rejects an invalid EdDSA signature #{signature.inspect}" do
        with_tmp_file(named: test_filename) do |file_path|
          expect do
            run_described_fastlane_action(
              site_id: test_site_id,
              api_token: test_api_token,
              product: test_product,
              build_type: test_build_type,
              visibility: test_visibility,
              platform: test_platform,
              version: test_version,
              file_path: file_path,
              ed_signature: signature
            )
          end.to raise_error(FastlaneCore::Interface::FastlaneError, 'EdDSA signature must be canonical base64 for exactly 64 bytes')
          expect(WebMock).not_to have_requested(:post, api_url)
        end
      end
    end

    it 'fails if site_id is empty' do
      with_tmp_file(named: test_filename) do |file_path|
        expect do
          run_described_fastlane_action(
            site_id: '',
            api_token: test_api_token,
            product: test_product,
            build_type: test_build_type,
            visibility: test_visibility,
            platform: test_platform,
            version: test_version,
            file_path: file_path
          )
        end.to raise_error(FastlaneCore::Interface::FastlaneError, 'Site ID cannot be empty')
      end
    end

    it 'fails if api_token is empty' do
      with_tmp_file(named: test_filename) do |file_path|
        expect do
          run_described_fastlane_action(
            site_id: test_site_id,
            api_token: '',
            product: test_product,
            build_type: test_build_type,
            visibility: test_visibility,
            platform: test_platform,
            version: test_version,
            file_path: file_path
          )
        end.to raise_error(FastlaneCore::Interface::FastlaneError, 'API token cannot be empty')
      end
    end

    it 'fails if product is empty' do
      with_tmp_file(named: test_filename) do |file_path|
        expect do
          run_described_fastlane_action(
            site_id: test_site_id,
            api_token: test_api_token,
            product: '',
            build_type: test_build_type,
            visibility: test_visibility,
            platform: test_platform,
            version: test_version,
            file_path: file_path
          )
        end.to raise_error(FastlaneCore::Interface::FastlaneError, 'Product cannot be empty')
      end
    end

    it 'fails if build_type is empty' do
      with_tmp_file(named: test_filename) do |file_path|
        expect do
          run_described_fastlane_action(
            site_id: test_site_id,
            api_token: test_api_token,
            product: test_product,
            build_type: '',
            visibility: test_visibility,
            platform: test_platform,
            version: test_version,
            file_path: file_path
          )
        end.to raise_error(FastlaneCore::Interface::FastlaneError, 'Build type cannot be empty')
      end
    end

    it 'fails if build_type is not a valid value' do
      with_tmp_file(named: test_filename) do |file_path|
        expect do
          run_described_fastlane_action(
            site_id: test_site_id,
            api_token: test_api_token,
            product: test_product,
            build_type: 'InvalidType',
            visibility: test_visibility,
            platform: test_platform,
            version: test_version,
            file_path: file_path
          )
        end.to raise_error(FastlaneCore::Interface::FastlaneError, 'Build type must be one of: Alpha, Beta, Nightly, Production, Prototype')
      end
    end

    it 'fails if visibility is not a valid symbol' do
      with_tmp_file(named: test_filename) do |file_path|
        expect do
          run_described_fastlane_action(
            site_id: test_site_id,
            api_token: test_api_token,
            product: test_product,
            build_type: test_build_type,
            visibility: :public, # Invalid value
            platform: test_platform,
            version: test_version,
            file_path: file_path
          )
        end.to raise_error(FastlaneCore::Interface::FastlaneError, 'Visibility must be one of: `:internal`, `:external`')
      end
    end

    it 'fails if platform is empty' do
      with_tmp_file(named: test_filename) do |file_path|
        expect do
          run_described_fastlane_action(
            site_id: test_site_id,
            api_token: test_api_token,
            product: test_product,
            build_type: test_build_type,
            visibility: test_visibility,
            platform: '',
            version: test_version,
            file_path: file_path
          )
        end.to raise_error(FastlaneCore::Interface::FastlaneError, 'Platform cannot be empty')
      end
    end

    it 'fails if platform is not a valid value' do
      with_tmp_file(named: test_filename) do |file_path|
        expect do
          run_described_fastlane_action(
            site_id: test_site_id,
            api_token: test_api_token,
            product: test_product,
            build_type: test_build_type,
            visibility: test_visibility,
            platform: 'InvalidPlatform',
            version: test_version,
            file_path: file_path
          )
        end.to raise_error(FastlaneCore::Interface::FastlaneError, "Platform must be one of: #{described_class::VALID_PLATFORMS.join(', ')}")
      end
    end

    it 'fails if version is empty' do
      with_tmp_file(named: test_filename) do |file_path|
        expect do
          run_described_fastlane_action(
            site_id: test_site_id,
            api_token: test_api_token,
            product: test_product,
            build_type: test_build_type,
            visibility: test_visibility,
            platform: test_platform,
            version: '',
            file_path: file_path
          )
        end.to raise_error(FastlaneCore::Interface::FastlaneError, 'Version cannot be empty')
      end
    end

    it 'fails if post_status is not a valid value' do
      with_tmp_file(named: test_filename) do |file_path|
        expect do
          run_described_fastlane_action(
            site_id: test_site_id,
            api_token: test_api_token,
            product: test_product,
            build_type: test_build_type,
            visibility: test_visibility,
            platform: test_platform,
            version: test_version,
            post_status: 'invalid_status',
            file_path: file_path
          )
        end.to raise_error(FastlaneCore::Interface::FastlaneError, 'Post status must be one of: publish, draft')
      end
    end

    it 'fails if the file does not exist' do
      expect do
        run_described_fastlane_action(
          site_id: test_site_id,
          api_token: test_api_token,
          product: test_product,
          build_type: test_build_type,
          visibility: test_visibility,
          platform: test_platform,
          version: test_version,
          file_path: 'non_existent_file.zip'
        )
      end.to raise_error(FastlaneCore::Interface::FastlaneError, "File not found at path 'non_existent_file.zip'")
    end

    it 'fails if install_type is not valid' do
      with_tmp_file(named: test_filename) do |file_path|
        expect do
          run_described_fastlane_action(
            site_id: test_site_id,
            api_token: test_api_token,
            product: test_product,
            build_type: test_build_type,
            visibility: test_visibility,
            platform: test_platform,
            version: test_version,
            file_path: file_path,
            install_type: 'InvalidType'
          )
        end.to raise_error(FastlaneCore::Interface::FastlaneError, 'Install type must be one of: Full Install, Update')
      end
    end
  end
end
