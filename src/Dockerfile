FROM ruby:3.3-slim

RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y \
      build-essential \
      git \
      libpq-dev \
      libyaml-dev \
      pkg-config && \
    rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/*

WORKDIR /rails

RUN gem install bundler --no-document && \
    gem install rails -v "~> 8.0" --no-document

EXPOSE 3000
CMD ["bin/rails", "server", "-b", "0.0.0.0"]
