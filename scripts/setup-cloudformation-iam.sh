#!/bin/bash
# CloudFormation service role に IAM 権限を付与するセットアップスクリプト
# 本テンプレートを使用する前に実行してください

set -Eeuo pipefail

# 設定
AWS_ACCOUNT_ID="${AWS_ACCOUNT_ID:-}"

# CloudFormation ロール名を指定（環境に合わせて変更）
# 使用例: CF_ROLE_NAME=MyCloudFormationRole bash setup-cloudformation-iam.sh
CF_ROLE_NAME="${CF_ROLE_NAME:-}"

# AWS_ACCOUNT_ID が指定されていない場合は自動取得
if [[ -z "$AWS_ACCOUNT_ID" ]]; then
  echo "AWS_ACCOUNT_ID を取得しています..."
  AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
  echo "AWS_ACCOUNT_ID: $AWS_ACCOUNT_ID"
fi

# CF_ROLE_NAME が指定されていない場合はエラー
if [[ -z "$CF_ROLE_NAME" ]]; then
  echo "❌ エラー: CloudFormation ロール名を指定してください"
  echo ""
  echo "使用方法:"
  echo "  CF_ROLE_NAME=<ロール名> bash setup-cloudformation-iam.sh"
  echo ""
  echo "例:"
  echo "  CF_ROLE_NAME=CloudFormationServiceRole bash setup-cloudformation-iam.sh"
  echo "  CF_ROLE_NAME=cdd-d00-iam-role-cfn-codepl bash setup-cloudformation-iam.sh"
  echo ""
  exit 1
fi

CF_ROLE_ARN="arn:aws:iam::${AWS_ACCOUNT_ID}:role/${CF_ROLE_NAME}"

echo "================================================"
echo "CloudFormation IAM Setup"
echo "================================================"
echo "Account ID: $AWS_ACCOUNT_ID"
echo "CloudFormation Role: $CF_ROLE_NAME"
echo "Role ARN: $CF_ROLE_ARN"
echo ""

# CloudFormation ロールへのポリシー付与
echo "Adding AdministratorAccess policy to CloudFormation role..."

# AdministratorAccess マネージドポリシーをアタッチ
aws iam attach-role-policy \
  --role-name "$CF_ROLE_NAME" \
  --policy-arn arn:aws:iam::aws:policy/AdministratorAccess

echo "✓ AdministratorAccess policy attached successfully"
echo ""

# 権限確認
echo "Verifying AdministratorAccess policy..."
ATTACHED=$(aws iam list-attached-role-policies \
  --role-name "$CF_ROLE_NAME" \
  --query 'AttachedPolicies[?PolicyName==`AdministratorAccess`]' \
  --output text)

if [[ -n "$ATTACHED" ]]; then
  echo "✓ AdministratorAccess policy is attached"
else
  echo "✗ Warning: AdministratorAccess policy not found"
fi

echo ""
echo "================================================"
echo "✓ Setup completed successfully"
echo "================================================"
echo ""
echo "You can now deploy the CloudFormation template:"
echo "  aws cloudformation create-stack \\"
echo "    --stack-name githubapp-test-vpc-stack \\"
echo "    --template-body file://src/vpc-ec2-autoscaling.yaml \\"
echo "    --parameters ParameterKey=EnvironmentPrefix,ParameterValue=githubapp-test \\"
echo "    --region ap-northeast-1 \\"
echo "    --role-arn $CF_ROLE_ARN"


