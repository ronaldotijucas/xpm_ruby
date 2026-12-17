require "spec_helper"

module XpmRuby
  module Schema
    RSpec.describe(Client) do
      let(:client_uuid) { "6fa8c9e2-1b4d-4f3a-9c7e-2d5b8a0f1e34" }

      context "with a valid Update schema" do
        context "with contacts" do
          it "should not raise an error" do
            hash = { "UUID" => client_uuid, "Name" => "Joe Bloggs Consulting", "Contacts" => [{ "Name" => "Joe Bloggs" }] }
            expect { Client::Update[hash] }.not_to raise_error
          end
        end

        context "without contacts" do
          it "should not raise an error" do
            hash = { "UUID" => client_uuid, "Name" => "Joe Bloggs Consulting" }
            expect { Client::Update[hash] }.not_to raise_error
          end
        end

        it "should coerce the types" do
          hash = { "UUID" => client_uuid, "Name" => "Joe Bloggs", "Phone" => "88880000" }
          add = Client::Update[hash]
          expect(add[:Phone]).to eql("88880000")
        end

        it "should keep the account and job manager UUIDs" do
          hash = {
            "UUID" => client_uuid,
            "AccountManagerUUID" => "0b3d6f2a-7c1e-4e8b-a5d9-3f6c2b1a0e47",
            "JobManagerUUID" => "9e2f4a6c-8b0d-4c1e-b7a3-5d8f0e2c4a69"
          }
          update = Client::Update[hash]
          expect(update[:AccountManagerUUID]).to eql("0b3d6f2a-7c1e-4e8b-a5d9-3f6c2b1a0e47")
          expect(update[:JobManagerUUID]).to eql("9e2f4a6c-8b0d-4c1e-b7a3-5d8f0e2c4a69")
        end
      end

      context "with an invalid Update schema" do
        it "should raise an error" do
          hash = { "Email" => "Joe Bloggs" }
          expect { Client::Update[hash] }.to raise_error(Dry::Types::MissingKeyError, /UUID is missing in Hash input/)
        end

        it "should raise an error on contacts" do
          hash = { "UUID" => client_uuid, "Name" => "Joe Bloggs Consulting", "Contacts" => [{ "Email" => "Joe Bloggs" }] }
          expect { Client::Update[hash] }.to raise_error(Dry::Types::SchemaError, /Name is missing in Hash input/)
        end
      end
    end
  end
end
